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

let display_fields ~vm:_ ~advancing ~target (fields: cob_field array) state =
  Eval.raising @@ fun () ->
  let device device =
    cob_display (S32.of_int_unsafe device)
      (if advancing then S32.one else S32.zero) fields
  in
  begin match target, fields with
    | Display_upon_sysout, _ -> device 0
    | Display_upon_syserr, _ -> device 1
    | Display_upon_printer, _ -> device 2
    | Display_upon_environment_name, [| f |] -> cob_display_environment f
    | Display_upon_environment_value, [| f |] -> cob_display_env_value f
    | Display_upon_argument_number, [| f |] -> cob_display_arg_number f
    | Display_upon_command_line, [| f |] -> cob_display_command_line f
    | (Display_upon_environment_name | Display_upon_environment_value |
       Display_upon_argument_number | Display_upon_command_line), _ ->
        invalid_arg "display_fields"
  end;
  Ok state
