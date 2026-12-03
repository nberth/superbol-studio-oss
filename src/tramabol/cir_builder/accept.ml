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

open Cobol_procedure.Types                                  (* for statements *)
open Cobol_common.Srcloc.TYPES
open Cir_types
open Types

open Syntax

(* --- *)

let error e = Error (NEL.one e)

let no_handler = { dual_handler_pos = []; dual_handler_neg = [] }

let acceptance env (item: ident with_loc) accept_source =
  let+ accept_target = Expr.resolve_data_reference env (Ident ~&item &@<- item)
  in
  { accept_target; accept_source }

let input_device (name: Cobol_ptree.name) =
  match String.uppercase_ascii name with
  | "SYSIN" | "CONSOLE" -> true
  | _ -> false

(** Translates an ACCEPT statement, and gives its exception handlers. *)
let translate env (stmt: accept_stmt with_loc) =
  let unsupported =
    error @@ Unsupported { stuff = Statement (Accept ~&stmt); loc = ~@stmt } in
  match ~&stmt with
  | AcceptGeneric item ->
      acceptance env item Accept_standard_input, no_handler
  | AcceptScreen { item; clauses = []; on_exception } ->
      acceptance env item Accept_standard_input, on_exception
  | AcceptFromDevice { item; device_item } when input_device ~&device_item ->
      acceptance env item Accept_standard_input, no_handler
  | AcceptTemporal { item; date_time } ->
      acceptance env item begin match date_time with
        | Date false -> Accept_date
        | Date true -> Accept_date_yyyymmdd
        | Day false -> Accept_day
        | Day true -> Accept_day_yyyyddd
        | DayOfWeek -> Accept_day_of_week
        | Time -> Accept_time
      end, no_handler
  | AcceptMisc { item; misc = AcceptUserName } ->
      acceptance env item Accept_user_name, no_handler
  | AcceptMisc { item; misc = AcceptExceptionStatus } ->
      acceptance env item Accept_exception_status, no_handler
  | AcceptFromEnv { item; env_item = Some name; on_exception } ->
      (let* name = Expr.resolve_data_reference env name in
       acceptance env item (Accept_environment name)), on_exception
  | AcceptFromEnv { item; env_item = None; on_exception } ->
      acceptance env item Accept_environment_value, on_exception
  | AcceptFromArg { item; on_exception } ->
      acceptance env item Accept_argument_value, on_exception
  | AcceptFromCmdLine { item; on_exception } ->
      acceptance env item Accept_command_line, on_exception
  | AcceptScreen _ | AcceptFromDevice _ | AcceptMisc _ | AcceptMsgCount _ ->
      unsupported, no_handler
