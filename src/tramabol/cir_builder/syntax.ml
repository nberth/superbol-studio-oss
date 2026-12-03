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

include Cobol_common.Srcloc.INFIX

let ( let* ) = Result.bind
let ( let+ ) a f = let* a in Ok (f a)
let ( and* ) r s =
  match r, s with
  | Ok r, Ok s -> Ok (r, s)
  | Error e, Ok _ |  Ok _, Error e -> Error e
  | Error e, Error f -> Error Types.NEL.(append f e)    (* note: reverse order *)
let ( and+ ) = ( and* )

let map_list ~f l =
  Result.map List.rev @@
  List.fold_left begin fun acc x ->
    let+ y = f x and+ acc in
    y :: acc
  end (Ok []) l

let map_option ~f = function
  | None -> Ok None
  | Some x -> let+ y = f x in Some y

module INFIX = struct
  let ( >>= ) = Result.bind
  let ( =<< ) a b = b >>= a
  let ( =|< ) = Result.map
  let ( >|= ) a b = b =|< a
end
