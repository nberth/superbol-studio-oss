(**************************************************************************)
(*                                                                        *)
(*                        SuperBOL OSS Studio                             *)
(*                                                                        *)
(*  Copyright (c) 2026 OCamlPro SAS                                       *)
(*                                                                        *)
(* All rights reserved.                                                   *)
(* This source code is licensed under the GNU Affero General Public       *)
(* License version 3 found in the LICENSE.md file in the root directory   *)
(* of this source tree.                                                   *)
(*                                                                        *)
(**************************************************************************)

(** Checks of subscripts and reference modifications, inserted before the
    statements and terminators that use them.

    Every straight statement evaluates all the references it uses before it
    stores any data (see {!Cir_types.straight_statement}), so these checks
    cover every access.  A VM need not check the bounds that are checked
    here.  When some of these checks are disabled, the VM does them
    instead. *)

open Cobol_common.Srcloc.TYPES
open Cir_types
open Types

open Syntax

(* --- *)

(** A check ends the program with [check_exception] at [check_loc] as soon as
    one of its conditions holds. *)
type 'f check =
  {
    check_conditions: 'f condition list;
    check_exception: 'f fatal_exception;
    check_loc: srcloc;
  }

let literal ~builder ~loc n =
  Literal.create ~builder
    (Cobol_data.Types.Integer_value (Z.of_int n) &@ loc)

(** The value of [r] when it is an integer constant; [None] when in doubt. *)
let constant_integer ~builder (r: _ field_reference) =
  match r.field_ref with
  | Field_in_memory _ -> None
  | Constant_field f -> builder.integer_constant f

(** Adds a check with the conditions of [conditions] that may hold, unless
    none may: each comes with a flag that tells whether it may hold. *)
let add_check rev_checks ~loc ~exn conditions =
  match List.filter_map (fun (c, may_hold) ->
      if may_hold then Some c else None) conditions with
  | [] ->
      rev_checks
  | check_conditions ->
      { check_conditions; check_exception = exn;
        check_loc = loc } :: rev_checks

(** Tells whether [v] may be outside [low..high]: [None] stands for a value
    that is unknown when building. *)
let may_be_below low = function Some v -> v < low | None -> true
let may_be_above high = function Some v -> v > high | None -> true

(* --- *)

(** Checks for the field reference [f], in reverse order. *)
let rec field_ref_checks ~builder rev_checks
    (f: _ field_reference) =
  field_checks ~builder rev_checks f.field_ref

and field_checks ~builder rev_checks = function
  | Constant_field _ ->
      Ok rev_checks
  | Field_in_memory { field; _ } ->
      resolved_field_checks ~builder rev_checks field

and resolved_field_checks ~builder rev_checks = function
  | Fixed_field _ ->
      Ok rev_checks
  | Table_field { cell_first_field; cell_index_field = index;
                  cell_index_max = max; _ } ->
      (* Same order as the VM: the index, then the cell, then the cells that
         contain it. *)
      let* rev_checks =
        field_ref_checks ~builder rev_checks index in
      let* rev_checks =
        if not (builder.fatal_exceptions (Bound Subscript_out_of_bounds))
        then Ok rev_checks else
          let loc = index.field_ref_loc in
          let i = constant_integer ~builder index in
          let+ one = literal ~builder ~loc 1
          and+ max_field = literal ~builder ~loc max in
          add_check rev_checks ~loc ~exn:(Subscript_exception { index; max })
            [Cond_compare { left = index; relation = Less; right = one },
             may_be_below 1 i;
             Cond_compare { left = index; relation = Greater;
                            right = max_field },
             may_be_above max i]
      in
      resolved_field_checks ~builder rev_checks cell_first_field

(** Size in bytes of a field in memory. *)
let field_size ~builder (f: _ field) =
  match f with
  | Constant_field _ ->
      None
  | Field_in_memory { field_info = { field_definition = def; _ }; _ } ->
      Some (builder.memory_size_in_bytes ~&def.field_size)

(** Checks of a reference modification of a field of [size] bytes.  The
    offset must be in [1..size].  Then, the length must not go past the end
    of the field. *)
let refmod_checks ~builder ~size rev_checks { refmod_left = offset;
                                               refmod_length } =
  let* rev_checks = field_ref_checks ~builder rev_checks offset in
  let o = constant_integer ~builder offset in
  let* rev_checks =
    let loc = offset.field_ref_loc in
    let+ one = literal ~builder ~loc 1
    and+ max_offset = literal ~builder ~loc size in
    add_check rev_checks ~loc ~exn:(Refmod_offset_exception { offset; size })
      [Cond_compare { left = offset; relation = Less; right = one },
       may_be_below 1 o;
       Cond_compare { left = offset; relation = Greater; right = max_offset },
       may_be_above size o]
  in
  match refmod_length with
  | None ->
      Ok rev_checks
  | Some length ->
      let* rev_checks = field_ref_checks ~builder rev_checks length in
      let l = constant_integer ~builder length in
      let loc = length.field_ref_loc in
      let+ one = literal ~builder ~loc 1
      and+ max_end = literal ~builder ~loc (size + 1) in
      let end_ = Arith_binop { left = Arith_operand offset; operator = Sum;
                               right = Arith_operand length; loc } in
      add_check rev_checks ~loc
        ~exn:(Refmod_length_exception { offset; length; size })
        [Cond_compare { left = length; relation = Less; right = one },
         may_be_below 1 l;
         Cond_numeric_compare { left = end_; relation = Greater;
                                right = Arith_operand max_end },
         may_be_above (size + 1) (Option.bind o @@ fun o ->
                                  Option.map (( + ) o) l)]

let data_ref_checks ~builder rev_checks (d: _ data_reference) =
  let* rev_checks = field_checks ~builder rev_checks d.data_field in
  match d.data_refmod, field_size ~builder d.data_field with
  | None, _ ->
      Ok rev_checks
  | Some { refmod_left; refmod_length = None }, _
    when constant_integer ~builder refmod_left = Some 1 ->
      Ok rev_checks                         (* the whole field: always valid *)
  | Some refmod, Some size
    when builder.fatal_exceptions (Bound Invalid_refmod) ->
      refmod_checks ~builder ~size rev_checks refmod
  | Some { refmod_left; refmod_length }, _ ->
      let* rev_checks = field_ref_checks ~builder rev_checks refmod_left in
      match refmod_length with
      | None -> Ok rev_checks
      | Some l -> field_ref_checks ~builder rev_checks l

let fold_checks ~f rev_checks l =
  List.fold_left (fun acc x -> let* acc in f acc x) (Ok rev_checks) l

let rec arithmetic_operands = function
  | Arith_operand f -> [f]
  | Arith_negation e -> arithmetic_operands e
  | Arith_binop { left; right; _ } ->
      arithmetic_operands left @ arithmetic_operands right

(** Field and data references that a statement uses. *)
let statement_references: _ straight_statement -> _ = function
  | IR_display { data_refs; _ } ->
      [], Array.to_list data_refs
  | IR_move { source; target } ->
      [], [source; target]
  | IR_arithmetic { operand; target; _ } ->
      [operand; target.target], []
  | IR_compute { expr; target; _ } ->
      arithmetic_operands expr @ [target.target], []
  | IR_evaluate_decimal { evaluated; _ } ->
      arithmetic_operands evaluated, []
  | IR_store_decimal { store_target; _ } ->
      [store_target.target], []
  | IR_divide_remainder { dividend; divisor; quotient_scale; remainder; _ } ->
      [dividend; divisor; quotient_scale; remainder], []
  | IR_inspect { inspected; inspection } ->
      List.concat_map begin fun { inspect_region; inspect_action } ->
        List.map (function Inspect_before x | Inspect_after x -> x)
          inspect_region @
        match inspect_action with
        | Inspect_characters x -> [x]
        | Inspect_occurrences { pattern; data; _ } -> [pattern; data]
        | Inspect_conversion { from; into } -> [from; into]
      end inspection.inspect_operations, [inspected]
  | IR_string { concat_target; concat_pointer; concat_parts } ->
      [], concat_target :: Option.to_list concat_pointer @
          List.concat_map begin fun { part_delimiter; part_sources } ->
            Option.to_list part_delimiter @ part_sources
          end concat_parts
  | IR_unstring { split_source; split_pointer; split_delimiters;
                  split_targets; split_tallying } ->
      [], split_source :: Option.to_list split_pointer @
          List.map (fun d -> d.delimiter) split_delimiters @
          List.concat_map begin fun t ->
            t.split_into :: Option.to_list t.split_delimiter_in @
            Option.to_list t.split_count
          end split_targets @
          Option.to_list split_tallying
  | IR_record_exception { flag; _ } ->
      [flag], []
  | IR_accept { accept_target; accept_source } ->
      [], accept_target :: match accept_source with
        | Accept_environment name -> [name]
        | _ -> []

let condition_references: _ condition -> _ = function
  | Cond_compare { left; right; _ } ->
      [left; right]
  | Cond_numeric_compare { left; right; _ } ->
      arithmetic_operands left @ arithmetic_operands right
  | Cond_class { subject; _ } ->
      [subject]
  | Cond_exception_raised _ ->
      []

let terminator_references: _ terminator -> _ = function
  | IR_branch { condition; _ } ->
      condition_references condition, []
  | IR_goto_depending { selector; _ } ->
      [selector], []
  | IR_set_counter { count; _ } ->
      [count], []
  | IR_stop { optional_status = Some status } ->
      [], [status]
  | IR_goto _ | IR_perform _ | IR_perform_exit _ | IR_count_down _
  | IR_fatal _ | IR_stop { optional_status = None } | IR_goback
  | IR_exit_program _ ->
      [], []

let checks ~builder (field_refs, data_refs) =
  let* rev_checks =
    fold_checks ~f:(field_ref_checks ~builder) [] field_refs in
  let+ rev_checks =
    fold_checks ~f:(data_ref_checks ~builder) rev_checks data_refs
  in
  List.rev rev_checks

(* --- *)

(** Blocks under construction, with labels that follow the ones of the given
    procedure. *)
type 'f blocks =
  {
    mutable next_label: label;
    mutable rev_blocks: (label * 'f basic_block) list;
  }

let new_label blocks =
  let label = blocks.next_label in
  blocks.next_label <- succ label;
  label

let add_block blocks label block =
  blocks.rev_blocks <- (label, block) :: blocks.rev_blocks

(** Ends the block at [label] with [checks].  Returns the label of the block
    that follows them. *)
let add_checks blocks ~label ~rev_stmts checks =
  List.fold_left begin fun (label, rev_stmts) check ->
    let fatal_label = new_label blocks in
    add_block blocks fatal_label
      { block_stmts = [||];
        block_term = IR_fatal check.check_exception &@ check.check_loc };
    let label, rev_stmts =
      List.fold_left begin fun (label, rev_stmts) condition ->
        let next = new_label blocks in
        let term = IR_branch { condition; if_true = fatal_label;
                               if_false = next } &@ check.check_loc in
        add_block blocks label
          { block_stmts = Array.of_list (List.rev rev_stmts);
            block_term = term };
        next, []
      end (label, rev_stmts) check.check_conditions
    in
    label, rev_stmts
  end (label, rev_stmts) checks

let check_block ~builder blocks label { block_stmts; block_term } =
  let* label, rev_stmts =
    Array.fold_left begin fun acc stmt ->
      let* label, rev_stmts = acc in
      let+ checks =
        checks ~builder (statement_references ~&stmt) in
      let label, rev_stmts = add_checks blocks ~label ~rev_stmts checks in
      label, stmt :: rev_stmts
    end (Ok (label, [])) block_stmts
  in
  let+ checks =
    checks ~builder (terminator_references ~&block_term) in
  let label, rev_stmts = add_checks blocks ~label ~rev_stmts checks in
  add_block blocks label { block_stmts = Array.of_list (List.rev rev_stmts);
                           block_term }

(** Inserts checks of subscripts and reference modifications before the
    statements and terminators that use them.  Does nothing if these checks
    are disabled. *)
let insert_checks ~builder (proc: _ procedure) =
  if not (builder.fatal_exceptions (Bound Subscript_out_of_bounds) ||
          builder.fatal_exceptions (Bound Invalid_refmod))
  then Ok proc else
    let blocks = { next_label = Array.length proc.proc_blocks;
                   rev_blocks = [] } in
    let+ () =
      Array.fold_left begin fun acc (label, block) ->
        let* () = acc in
        check_block ~builder blocks label block
      end (Ok ()) (Array.mapi (fun i b -> i, b) proc.proc_blocks)
    in
    let proc_blocks = Array.make blocks.next_label None in
    List.iter (fun (label, b) -> proc_blocks.(label) <- Some b)
      blocks.rev_blocks;
    { proc with proc_blocks = Array.map Option.get proc_blocks }
