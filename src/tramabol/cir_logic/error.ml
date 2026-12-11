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

open Types

(* --- *)

let localize_errors ~loc =
  Result.map_error @@ NEL.map ~f:begin fun error ->
    match error.loc with
    | None -> { error with loc = Some loc }
    | Some _ -> error
  end

(* --- *)

(** Describes a fatal exception, without the values of the data it refers
    to. *)
let of_fatal_exception
  : _ Cir_types.fatal_exception -> runtime_error = function
  | Subscript_exception _ -> Cobol_exception (Bound Subscript_out_of_bounds)
  | Refmod_offset_exception _
  | Refmod_length_exception _ -> Cobol_exception (Bound Invalid_refmod)
  | Division_by_zero_exception -> Cobol_exception (Size Division_by_zero)
  | Size_error_exception -> Cobol_exception (Size Other_size_error)

(* --- *)

let loc_retriever_for_extended_type () =
  let l = ref [] in
  (fun (g: _ -> Cobol_common.Srcloc.TYPES.srcloc option) -> l := g :: !l),
  (fun e ->
     let rec aux = function
       | [] -> None
       | g :: tl -> match g e with None -> aux tl | Some _ as res -> res
     in
     aux !l)

let register_runtime_error_loc_retriever, loc =
  loc_retriever_for_extended_type ()

let register_loc_retrievers () =

  register_runtime_error_loc_retriever begin function
    | Unsupported_runtime_operation _
    | Step_budget_exhausted _
    | Perform_stack_overflow _
    | Cobol_exception _ ->
        None
    | _ ->
        None
  end
