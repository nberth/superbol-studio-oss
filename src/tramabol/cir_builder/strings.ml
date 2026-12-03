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

open Syntax

(* --- *)

let operand env ~loc (x: ident_or_literal) =
  Expr.resolve_data_reference env (x &@ loc)

let ident env ~loc i =
  operand env ~loc (Ident i)

(** Groups sources up to the next one with a DELIMITED phrase.  Trailing
    sources are delimited by SIZE. *)
let concat_parts env ~loc (sources: string_source list) =
  let close part_delimiter rev_sources parts =
    let+ part_delimiter = map_option part_delimiter ~f:(operand env ~loc)
    and+ part_sources =
      map_list (List.rev rev_sources) ~f:(operand env ~loc) in
    { part_delimiter; part_sources } :: parts
  in
  let* rev_parts, rev_sources =
    List.fold_left begin fun acc { string_source; string_delimiter } ->
      let* parts, rev_sources = acc in
      let rev_sources = string_source :: rev_sources in
      match string_delimiter with
      | None ->
          Ok (parts, rev_sources)
      | Some StringDelimiterSize ->
          let+ parts = close None rev_sources parts in
          parts, []
      | Some StringDelimiter d ->
          let+ parts = close (Some d) rev_sources parts in
          parts, []
    end (Ok ([], [])) sources
  in
  let+ rev_parts =
    match rev_sources with
    | [] -> Ok rev_parts
    | _ -> close None rev_sources rev_parts
  in
  List.rev rev_parts

let translate_string env (stmt: string_stmt with_loc) =
  let loc = ~@stmt in
  let { string_sources; string_target; string_pointer; _ } = ~&stmt in
  let+ concat_target = ident env ~loc string_target
  and+ concat_pointer = map_option string_pointer ~f:(ident env ~loc)
  and+ concat_parts = concat_parts env ~loc string_sources in
  { concat_target; concat_pointer; concat_parts }

let translate_unstring env (stmt: unstring_stmt with_loc) =
  let loc = ~@stmt in
  let { unstring_source; unstring_delimiters; unstring_targets;
        unstring_pointer; unstring_tallying; _ } = ~&stmt in
  let+ split_source = ident env ~loc unstring_source
  and+ split_pointer = map_option unstring_pointer ~f:(ident env ~loc)
  and+ split_delimiters =
    map_list unstring_delimiters ~f:begin fun { unstring_delimiter;
                                                unstring_delimiter_by_all } ->
      let+ delimiter = operand env ~loc unstring_delimiter in
      { delimiter; delimiter_all = unstring_delimiter_by_all }
    end
  and+ split_targets =
    map_list unstring_targets ~f:begin fun { unstring_target;
                                             unstring_target_delimiter;
                                             unstring_target_count } ->
      let+ split_into = ident env ~loc unstring_target
      and+ split_delimiter_in =
        map_option unstring_target_delimiter ~f:(ident env ~loc)
      and+ split_count = map_option unstring_target_count ~f:(ident env ~loc) in
      { split_into; split_delimiter_in; split_count }
    end
  and+ split_tallying = map_option unstring_tallying ~f:(ident env ~loc) in
  { split_source; split_pointer; split_delimiters; split_targets;
    split_tallying }
