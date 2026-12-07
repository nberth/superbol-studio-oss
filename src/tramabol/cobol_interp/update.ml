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

open Ezlibcob.V1
open Cir_types

open Cir_logic.Syntax

(* --- *)

let move ~vm:_ value ~into state =
  cob_move value into;
  Ok state

let inspect ~vm:_ inspected { inspect_mode; inspect_operations } state =
  begin match inspect_mode with
    | Inspect_tallying -> cob_inspect_init inspected U32.zero
    | Inspect_replacing -> cob_inspect_init inspected U32.one
    | Inspect_converting -> cob_inspect_init_converting inspected
  end;
  List.iter begin fun { inspect_region; inspect_action } ->
    cob_inspect_start ();
    List.iter begin function
      | Inspect_before x -> cob_inspect_before x
      | Inspect_after x -> cob_inspect_after x
    end inspect_region;
    match inspect_action with
    | Inspect_characters x ->
        cob_inspect_characters x
    | Inspect_occurrences { scope = Inspect_all; pattern; data } ->
        cob_inspect_all data pattern
    | Inspect_occurrences { scope = Inspect_leading; pattern; data } ->
        cob_inspect_leading data pattern
    | Inspect_occurrences { scope = Inspect_first; pattern; data } ->
        cob_inspect_first data pattern
    | Inspect_conversion { from; into } ->
        cob_inspect_converting from into
  end inspect_operations;
  if inspect_mode <> Inspect_converting then cob_inspect_finish ();
  Ok state

let field_or_null = function
  | Some f -> f
  | None -> CobField.null ()

let string_concat ~vm:_ { concat_target; concat_pointer; concat_parts } state =
  Eval.raising @@ fun () ->
  cob_string_init concat_target (field_or_null concat_pointer);
  List.iter begin fun { part_delimiter; part_sources } ->
    cob_string_delimited (field_or_null part_delimiter);
    List.iter cob_string_append part_sources
  end concat_parts;
  cob_string_finish ();
  Ok state

let unstring ~vm:_ { split_source; split_pointer; split_delimiters;
                     split_targets; split_tallying } state =
  Eval.raising @@ fun () ->
  cob_unstring_init split_source (field_or_null split_pointer)
    (U64.of_int_unsafe @@ List.length split_delimiters);
  List.iter begin fun { delimiter; delimiter_all } ->
    cob_unstring_delimited delimiter
      (if delimiter_all then U32.one else U32.zero)
  end split_delimiters;
  List.iter begin fun { split_into; split_delimiter_in; split_count } ->
    cob_unstring_into split_into (field_or_null split_delimiter_in)
      (field_or_null split_count)
  end split_targets;
  Option.iter cob_unstring_tallying split_tallying;
  cob_unstring_finish ();
  Ok state

let accept ~vm:_ { accept_target = f; accept_source } state =
  Eval.raising @@ fun () ->
  begin match accept_source with
    | Accept_standard_input -> cob_accept f
    | Accept_date -> cob_accept_date f
    | Accept_date_yyyymmdd -> cob_accept_date_yyyymmdd f
    | Accept_day -> cob_accept_day f
    | Accept_day_yyyyddd -> cob_accept_day_yyyyddd f
    | Accept_day_of_week -> cob_accept_day_of_week f
    | Accept_time -> cob_accept_time f
    | Accept_user_name -> cob_accept_user_name f
    | Accept_exception_status -> cob_accept_exception_status f
    | Accept_environment name -> cob_get_environment name f
    | Accept_environment_value -> cob_accept_environment f
    | Accept_argument_value -> cob_accept_arg_value f
    | Accept_command_line -> cob_accept_command_line f
  end;
  Ok state

let store_option flag =
  CobStoreOpt.(to_int @@ enc flag)

let store_options ~rounded ~keep_on_size_error =
  S32.of_int_unsafe @@
  (if rounded then store_option COB_STORE_ROUND else 0) lor
  (if keep_on_size_error then store_option COB_STORE_KEEP_ON_OVERFLOW else 0)

let arithmetic ~vm:_ operator operand ~target ~rounded ~keep_on_size_error
    state =
  Eval.raising @@ fun () ->
  let options = store_options ~rounded ~keep_on_size_error in
  begin match operator with
    | Add -> cob_add target operand options
    | Subtract -> cob_sub target operand options
    | Multiply -> cob_mul target operand options
    | Divide -> cob_div target operand options
  end;
  Ok state

let record_exception ~vm:_ condition ~flag state =
  if Eval.exception_raised condition
  then cob_set_int flag (S32.of_int_unsafe 1);
  Ok state

let compute ~vm expression ~target ~rounded ~keep_on_size_error state =
  Eval.raising @@ fun () ->
  Eval.with_decimal begin fun d ->
    let+ () = Eval.arithmetic ~vm d expression in
    let options = store_options ~rounded ~keep_on_size_error in
    ignore (cob_decimal_get_field d target options : S32.t);
    state
  end

(** Decimal registers.  They are allocated on first use and never freed,
    because a program uses very few of them. *)
let registers: (decimal_register, CobDecimal.t cptr) Hashtbl.t =
  Hashtbl.create 1

let register r =
  match Hashtbl.find_opt registers r with
  | Some d ->
      d
  | None ->
      let d = CobDecimal.create () in
      cob_decimal_init d;
      Hashtbl.add registers r d;
      d

let evaluate_decimal ~vm expression ~into state =
  Eval.raising @@ fun () ->
  let+ () = Eval.arithmetic ~vm (register into) expression in
  state

(** When the register holds the result of a division by zero, libcob leaves
    the target unchanged and raises EC-SIZE-OVERFLOW, because the exceptions
    of the division were cleared. *)
let store_decimal ~vm:_ r ~target ~rounded ~keep_on_size_error state =
  Eval.raising @@ fun () ->
  let options = store_options ~rounded ~keep_on_size_error in
  ignore (cob_decimal_get_field (register r) target options : S32.t);
  Ok state

(** Computes the truncated quotient into [quotient_scale], as
    [cob_div_quotient] does, then stores the remainder.  Of the exceptions of
    the quotient, only a division by zero is kept. *)
let divide_remainder ~vm:_ ~dividend ~divisor ~quotient_scale ~remainder
    ~keep_on_size_error state =
  Eval.raising @@ fun () ->
  cob_div_quotient dividend divisor quotient_scale
    (store_options ~rounded:false ~keep_on_size_error:false);
  if not (Eval.exception_raised (Size_condition Division_by_zero_raised))
  then cob_reset_exception_code ();
  cob_div_remainder remainder
    (store_options ~rounded:false ~keep_on_size_error);
  Ok state
