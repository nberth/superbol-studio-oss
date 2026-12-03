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

let start ~args =
  let args = "main" :: args in
  let argc = List.length args in
  let argv = CArray.create (CPtr Char) (argc + 1) in
  List.iteri begin fun i arg ->
    CArray.set argv i (CArray.to_ptr (CArray.of_string (arg ^ "\000")))
  end args;
  CArray.set argv argc (CPtr.null Char);
  cob_init (S32.of_int_unsafe argc) (CArray.to_ptr argv)

let stop () =
  (* Never leave the interpreter like this... *)
  (* cob_stop_run S32.zero *)
  ()

let run ~args ~f =
  start ~args;
  let res = try f () with e -> stop (); raise e in
  stop ();
  res
