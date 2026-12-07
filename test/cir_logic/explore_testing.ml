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

(** Test-only builder and non-deterministic manager.  Abstracts away from data:
    fields are only described by their name or value, conditions are unknown,
    and execution traces are recorded functionally. *)

open Cir_types
open Cir_logic.Types

open Cobol_common.Srcloc.INFIX

type field = string

module COUNTERS = Map.Make (Int)

(** Counter values are abstracted with intervals. *)
type state =
  {
    rev_trace: string list;
    ws_initializations: int;
    counters: (int * int) COUNTERS.t;
  }

let initial_state =
  { rev_trace = []; ws_initializations = 0; counters = COUNTERS.empty }

let () =
  Cir_builder.Error.register_loc_retrievers ();
  Cir_builder.Printer.register_printers ();
  Cir_logic.Error.register_loc_retrievers ();
  Cir_logic.Printer.register_printers ()

let builder ~fatal_exceptions ~iso_remainder
  : (field, unit, unit) Cir_builder.Types.builder =
  {
    create_record_data = begin fun record_definition ->
      Ok { record_memory = (); record_definition }
    end;
    create_field_from_definition = begin fun def _record ->
      Ok (match ~&def.field_qualname with
          | Some qn -> Pretty.to_string "%a" Cobol_ptree.pp_qualname ~&qn
          | None -> "<anonymous>")
    end;
    create_field_from_literal_value = begin fun lit ->
      Ok (Pretty.to_string "%a" Cobol_data.Printer.pp_value ~&lit)
    end;
    memory_size_in_bytes = Cobol_data.Memory.as_bytes;
    integer_constant = int_of_string_opt;         (* fields are printed values *)
    create_module_memory = (fun ~name:_ ~source_file:_ -> ());
    const_fields = Cir_builder.Types.CONST_TABLE.create 7;
    fatal_exceptions;
    iso_remainder;
  }

let rec describe_field: field Cir_types.field -> field = function
  | Constant_field f
  | Field_in_memory { field = Fixed_field f; _ } -> f
  | Field_in_memory { field = Table_field c; field_info } ->
      describe_field (Field_in_memory { field = c.cell_first_field;
                                        field_info })

(** Interval of the possible values of a count. *)
let count_interval f =
  match int_of_string_opt f with
  | Some i -> i, i
  | None -> 0, 2

(** Possible outcomes of decrementing a counter if it is positive. *)
let count_down counter state =
  let lo, hi = COUNTERS.find counter state.counters in
  let with_interval i =
    { state with counters = COUNTERS.add counter i state.counters }
  in
  List.filter_map Fun.id [
    if lo <= 0 then Some (with_interval (0, 0), false)
    else None;
    if hi > 0 then Some (with_interval (max 0 (pred lo), pred hi), true)
    else None;
  ]

let merge_outcomes step_outcomes rev_results rev_configs =
  let rev_running, rev_results =
    NEL.fold_left ~f:begin fun (rev_running, rev_results) -> function
      | Running config ->
          config :: rev_running, rev_results
      | Halted { state; status } ->
          rev_running, Ok (state, status) :: rev_results
    end ([], rev_results) step_outcomes
  in
  (* merge for depth-first *)
  rev_results, List.rev_append rev_running rev_configs

let manager: (field, unit, unit, unit, state, nondet) manager =
  {
    mode = Nondet_mode { merge_outcomes } ;
    enter_module = (fun () ~params:_ state -> Ok state);
    leave_module = (fun () state -> Ok state);
    module_ws_initialized = begin fun () state ->
      Ok (state, state.ws_initializations > 0)
    end;
    module_ws_initialization_done = begin fun () state ->
      Ok { state with ws_initializations = succ state.ws_initializations }
    end;
    init_field = (fun ~vm:_ _ state -> Ok state);
    field_value = begin fun ~vm:_ f state ->
      Ok (state, describe_field f.field_ref)
    end;
    data_value = begin fun ~vm:_ d state ->
      Ok (state, describe_field d.data_field)
    end;
    eval_condition = (fun ~vm:_ _ state -> Ok (state, ()));
    fatal_error = begin fun ~vm:_ e state ->
      Ok (state, Cir_logic.Error.of_fatal_exception e)
    end;
    decide = begin fun ~vm:_ () state ->
      Ok (Nondet NEL.((state, true) :: One (state, false)))
    end;
    decide_int_value = begin fun ~vm:_ f ~bounds:(lb, ub) state ->
      let selection i = state, if i >= lb && i <= ub then Some i else None in
      match int_of_string_opt f with
      | Some i ->
          Ok (Nondet (NEL.one @@ selection i))
      | None ->
          let ascending =
            NEL.of_rev_list @@
            List.init (ub - lb + 1) (fun i -> selection @@ ub - i)
          in
          Ok (Nondet ((state, None) :: ascending))           (* [None] upfront *)
    end;
    set_counter = begin fun ~vm:_ counter f state ->
      let i = count_interval f in
      Ok { state with counters = COUNTERS.add counter i state.counters }
    end;
    count_down = begin fun ~vm:_ counter state ->
      Ok (Nondet (NEL.of_list (count_down counter state)))
    end;
    display_fields = begin fun ~vm:_ ~advancing:_ ~target:_ fields state ->
      let line = String.concat "" (Array.to_list fields) in
      Ok { state with rev_trace = line :: state.rev_trace }
    end;
    move = (fun ~vm:_ _ ~into:_ state -> Ok state);
    arithmetic = begin fun ~vm:_ _ _ ~target:_ ~rounded:_ ~keep_on_size_error:_
        state -> Ok state
    end;
    record_exception = (fun ~vm:_ _ ~flag:_ state -> Ok state);
    compute = begin fun ~vm:_ _ ~target:_ ~rounded:_ ~keep_on_size_error:_
        state -> Ok state
    end;
    evaluate_decimal = (fun ~vm:_ _ ~into:_ state -> Ok state);
    store_decimal = begin fun ~vm:_ _ ~target:_ ~rounded:_ ~keep_on_size_error:_
        state -> Ok state
    end;
    divide_remainder = begin fun ~vm:_ ~dividend:_ ~divisor:_ ~quotient_scale:_
        ~remainder:_ ~keep_on_size_error:_ state -> Ok state
    end;
    inspect = (fun ~vm:_ _ _ state -> Ok state);
    string_concat = (fun ~vm:_ _ state -> Ok state);
    unstring = (fun ~vm:_ _ state -> Ok state);
    accept = (fun ~vm:_ _ state -> Ok state);
    stop = begin fun ~vm:_ ?status state ->
      Ok (state, Option.value status ~default:"0")
    end;
  }

let pp_path ppf = function
  | Ok ({ rev_trace; _ }, status) ->
      Pretty.print ppf "@[<h>%a@] (status %s)"
        Fmt.(list ~sep:(any ",@ ") string) (List.rev rev_trace) status
  | Error errors ->
      Pretty.print ppf "@[%a@]"
        (Cir_logic.Printer.pp_localized_runtime_errors
           ~platform:Prog_common.platform) errors

let with_modules
    ?(fatal_exceptions = Cir_builder.Types.default_fatal_exceptions)
    ?(iso_remainder = false) contents ~f =
  let builder = builder ~fatal_exceptions ~iso_remainder in
  Prog_typeck.typeck contents |>
  Cobol_common.Diagnostics.show_n_forget ~set_status:false ~ppf:Fmt.stdout
    ~platform:Prog_common.platform |> fun typeck_outputs ->
  Cobol_unit.Group.fold begin fun unit () ->
    match Cir_builder.Module.of_cobol_unit ~builder unit with
    | Error errors ->
        Cir_builder.Printer.pp_errors ~platform:Prog_common.platform
          Fmt.stdout errors
    | Ok m ->
        f m
  end typeck_outputs.group ()

(** Prints the trace and outcome of every execution path. *)
let explore ?max_steps ?fatal_exceptions ?iso_remainder contents =
  let options = { Cir_logic.Main.default_run_options with max_steps } in
  with_modules ?fatal_exceptions ?iso_remainder contents ~f:begin fun m ->
    let Nondet paths =
      Cir_logic.Main.run_module ~options ~vm:manager m initial_state
    in
    NEL.iter paths ~f:(Pretty.out "%a@." pp_path)
  end

(** Runs a module twice, from the state reached on the first path of the first
    run, and prints the number of initializations of its WORKING-STORAGE. *)
let reenter contents =
  let run m state =
    let Nondet paths = Cir_logic.Main.run_module ~vm:manager m state in
    Result.map fst (NEL.hd paths)
  in
  with_modules contents ~f:begin fun m ->
    match Result.bind (run m initial_state) (run m) with
    | Ok { ws_initializations; _ } ->
        Pretty.out "WORKING-STORAGE initializations: %d@." ws_initializations
    | Error _ as path ->
        Pretty.out "%a@." pp_path path
  end

(* --- *)

(** Compact printing of the CIR, with one line per statement. *)

let rec pp_field ppf : field Cir_types.field -> unit = function
  | Constant_field f
  | Field_in_memory { field = Fixed_field f; _ } ->
      Fmt.string ppf f
  | Field_in_memory { field = Table_field c; field_info } ->
      Fmt.pf ppf "%a(%a)"
        pp_field (Field_in_memory { field = c.cell_first_field; field_info })
        pp_field_ref c.cell_index_field

and pp_field_ref ppf (f: _ field_reference) =
  pp_field ppf f.field_ref

let pp_data_ref ppf (d: _ data_reference) =
  match d.data_refmod with
  | None ->
      pp_field ppf d.data_field
  | Some { refmod_left; refmod_length } ->
      Fmt.pf ppf "%a(%a:%a)" pp_field d.data_field pp_field_ref refmod_left
        Fmt.(option pp_field_ref) refmod_length

let rec pp_expr ppf = function
  | Arith_operand f ->
      pp_field_ref ppf f
  | Arith_negation e ->
      Fmt.pf ppf "-(%a)" pp_expr e
  | Arith_binop { left; operator; right; _ } ->
      Fmt.pf ppf "(%a %s %a)" pp_expr left
        (match operator with
         | Sum -> "+" | Difference -> "-" | Product -> "*" | Quotient -> "/"
         | Power -> "**")
        pp_expr right

let pp_target ppf { target; rounded } =
  Fmt.pf ppf "%a%s" pp_field_ref target (if rounded then " rounded" else "")

let pp_keep ppf keep =
  if keep then Fmt.string ppf " (keep on size error)"

let pp_relation ppf r =
  Fmt.string ppf (match r with Equal -> "=" | Less -> "<" | Greater -> ">")

let pp_condition ppf = function
  | Cond_compare { left; relation; right } ->
      Fmt.pf ppf "%a %a %a" pp_field_ref left pp_relation relation
        pp_field_ref right
  | Cond_numeric_compare { left; relation; right } ->
      Fmt.pf ppf "%a %a %a" pp_expr left pp_relation relation pp_expr right
  | Cond_class { subject; _ } ->
      Fmt.pf ppf "class of %a" pp_field_ref subject
  | Cond_exception_raised c ->
      Fmt.pf ppf "raised %a" pp_exception_condition c

let pp_statement ppf = function
  | IR_move { source; target } ->
      Fmt.pf ppf "move %a to %a" pp_data_ref source pp_data_ref target
  | IR_arithmetic { operator; operand; target; keep_on_size_error } ->
      let operator, preposition = match operator with
        | Add -> "add", "to" | Subtract -> "subtract", "from"
        | Multiply -> "multiply", "by" | Divide -> "divide", "into"
      in
      Fmt.pf ppf "%s %a %s %a%a" operator pp_field_ref operand preposition
        pp_target target pp_keep keep_on_size_error
  | IR_compute { expr; target; keep_on_size_error } ->
      Fmt.pf ppf "compute %a = %a%a" pp_target target
        pp_expr expr pp_keep keep_on_size_error
  | IR_evaluate_decimal { evaluated; into } ->
      Fmt.pf ppf "r%d := %a" into pp_expr evaluated
  | IR_store_decimal { stored; store_target; store_keep_on_size_error } ->
      Fmt.pf ppf "store r%d into %a%a" stored pp_target store_target
        pp_keep store_keep_on_size_error
  | IR_divide_remainder { dividend; divisor; quotient_scale; remainder;
                          keep_on_size_error } ->
      Fmt.pf ppf "remainder of %a / %a (scale of %a) into %a%a"
        pp_field_ref dividend pp_field_ref divisor pp_field_ref quotient_scale
        pp_field_ref remainder pp_keep keep_on_size_error
  | IR_record_exception { flag; recorded } ->
      Fmt.pf ppf "record %a in %a" pp_exception_condition recorded
        pp_field_ref flag
  | IR_display { data_refs; _ } ->
      Fmt.pf ppf "display %a" Fmt.(array ~sep:sp pp_data_ref) data_refs
  | IR_inspect _ -> Fmt.string ppf "inspect"
  | IR_string _ -> Fmt.string ppf "string"
  | IR_unstring _ -> Fmt.string ppf "unstring"
  | IR_accept _ -> Fmt.string ppf "accept"

let pp_terminator ppf = function
  | IR_goto l ->
      Fmt.pf ppf "goto %d" l
  | IR_branch { condition; if_true; if_false } ->
      Fmt.pf ppf "if %a then %d else %d" pp_condition condition if_true if_false
  | IR_fatal e ->
      Fmt.pf ppf "fatal %s" begin match e with
        | Subscript_exception _ -> "subscript"
        | Refmod_offset_exception _ -> "refmod offset"
        | Refmod_length_exception _ -> "refmod length"
        | Division_by_zero_exception -> "division by zero"
        | Size_error_exception -> "size error"
      end
  | IR_stop _ | IR_goback | IR_exit_program _ ->
      Fmt.string ppf "stop"
  | IR_goto_depending _ | IR_perform _ | IR_perform_exit _
  | IR_set_counter _ | IR_count_down _ ->
      Fmt.string ppf "<control>"

(** Prints the blocks of the procedure of every module. *)
let show_cir ?fatal_exceptions ?iso_remainder contents =
  with_modules ?fatal_exceptions ?iso_remainder contents ~f:begin fun m ->
    Array.iteri begin fun label { block_stmts; block_term } ->
      Pretty.out "%d:@." label;
      Array.iter (fun s -> Pretty.out "  %a@." pp_statement ~&s) block_stmts;
      Pretty.out "  %a@." pp_terminator ~&block_term
    end m.module_proc.proc_blocks
  end
