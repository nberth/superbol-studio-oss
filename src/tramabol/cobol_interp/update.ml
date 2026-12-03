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
open Types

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
  cob_string_init concat_target (field_or_null concat_pointer);
  List.iter begin fun { part_delimiter; part_sources } ->
    cob_string_delimited (field_or_null part_delimiter);
    List.iter cob_string_append part_sources
  end concat_parts;
  cob_string_finish ();
  Ok state

let unstring ~vm:_ { split_source; split_pointer; split_delimiters;
                     split_targets; split_tallying } state =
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

let store_options ~rounded ~checked =
  S32.of_int_unsafe @@
  (if rounded then store_option COB_STORE_ROUND else 0) lor
  (if checked then store_option COB_STORE_KEEP_ON_OVERFLOW else 0)

(** Exception codes of the EC-SIZE class (as per libcob's `exception.def`). *)
let ec_size_class = 0x1000
let ec_size_zero_divide = 0x1007

(** Runs [f], and reports any size error as a runtime error if it is fatal. *)
let with_size_error_check ~options ~checked f =
  if checked || not options.fatal_size_error
  then f ()
  else begin
    cob_reset_exception_code ();
    let* () = f () in
    match cob_get_exception_code () with
    | code when code = ec_size_zero_divide ->
        Status.runtime_error Division_by_zero
    | code when code land 0xff00 = ec_size_class ->
        Status.runtime_error Size_error
    | _ ->
        Ok ()
  end

let is_zero_field f =
  S32.to_int_unsafe (cob_cmp_int f S32.zero) = 0

let arithmetic ~options ~vm:_ operator operand ~target ~rounded ~checked
    state =
  let store_options = store_options ~rounded ~checked in
  let* () =
    if operator = Divide && options.fatal_division_by_zero && not checked &&
       is_zero_field operand
    then Status.runtime_error Division_by_zero
    else Ok ()
  in
  let+ () =
    with_size_error_check ~options ~checked begin fun () ->
      Ok (match operator with
          | Add -> cob_add target operand store_options
          | Subtract -> cob_sub target operand store_options
          | Multiply -> cob_mul target operand store_options
          | Divide -> cob_div target operand store_options)
    end
  in
  state

let compute ~options ~vm expression ~targets ~checked state =
  let+ () =
    with_size_error_check ~options ~checked begin fun () ->
      Eval.with_decimal begin fun d ->
        let+ () = Eval.arithmetic ~options ~guarded:checked ~vm d expression in
        NEL.iter targets ~f:begin fun (target, rounded) ->
          let options = store_options ~rounded ~checked in
          ignore (cob_decimal_get_field d target options : S32.t)
        end
      end
    end
  in
  state

let divide_quotient ~options ~vm:_ ~dividend ~divisor ~quotient ~rounded
    ~checked state =
  let* () =
    if options.fatal_division_by_zero && not checked && is_zero_field divisor
    then Status.runtime_error Division_by_zero
    else Ok ()
  in
  let+ () =
    with_size_error_check ~options ~checked begin fun () ->
      Ok (cob_div_quotient dividend divisor quotient
            (store_options ~rounded ~checked))
    end
  in
  state

let remainder ~options ~vm:_ target ~checked state =
  if checked && options.iso_remainder &&
     cob_get_exception_code () land 0xff00 = ec_size_class
  then Ok state
  else
    let+ () =
      with_size_error_check ~options ~checked begin fun () ->
        Ok (cob_div_remainder target (store_options ~rounded:false ~checked))
      end
    in
    state

(** Exception codes (as per libcob's `exception.def`). *)
let ec_overflow_class = 0x0a00
let ec_screen_class = 0x0f00
let ec_imp_accept = 0x0601
let ec_imp_display = 0x0602

let clear_exceptions ~vm:_ state =
  cob_reset_exception_code ();
  Ok state

let exception_raised ~vm:_ (condition: Cir_logic.Types.exception_condition)
    state =
  let code = cob_get_exception_code () in
  Ok (state, match condition with
     | Size_error_condition -> code land 0xff00 = ec_size_class
     | Overflow_condition -> code land 0xff00 = ec_overflow_class
     | Accept_condition -> code land 0xff00 = ec_screen_class ||
                           code = ec_imp_accept
     | Display_condition -> code land 0xff00 = ec_screen_class ||
                            code = ec_imp_display)
