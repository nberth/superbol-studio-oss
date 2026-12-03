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

let map_list ~f l =
  Result.map List.rev @@
  List.fold_left begin fun acc x ->
    let+ y = f x and+ acc in
    y :: acc
  end (Ok []) l

let operand env ~loc (x: ident_or_nonnum) =
  Expr.resolve_field_reference env (x &@ loc)

let region env ~loc ~unsupported (wheres: inspect_where list) =
  map_list wheres ~f:begin fun (direction, reference) ->
    match direction, reference with
    | Cobol_ptree.InspectBefore, NEL.One x ->
        let+ x = operand env ~loc x in
        Inspect_before x
    | Cobol_ptree.InspectAfter, NEL.One x ->
        let+ x = operand env ~loc x in
        Inspect_after x
    | _ ->
        error unsupported
  end

let operation env ~loc ~unsupported wheres inspect_action =
  let+ inspect_region = region env ~loc ~unsupported wheres in
  { inspect_region; inspect_action }

let occurrences env ~loc ~unsupported ~scope ~pattern ~data wheres =
  let* pattern = operand env ~loc pattern in
  operation env ~loc ~unsupported wheres @@
  Inspect_occurrences { scope; pattern; data }

let tallying env ~loc ~unsupported { tallying_target; tallying_clauses } =
  let* counter = Expr.resolve_qualident env (tallying_target &@ loc) in
  Result.map List.concat @@
  map_list tallying_clauses ~f:begin fun clause ->
    let loc = ~@clause in
    match ~&clause with
    | TallyingCharacters wheres ->
        let+ op =
          operation env ~loc ~unsupported wheres (Inspect_characters counter)
        in
        [op]
    | TallyingRange (range, specs) ->
        let scope = match range with
          | TallyAll -> Inspect_all
          | TallyLeading -> Inspect_leading
        in
        map_list specs ~f:begin fun { tallying_item; tallying_where } ->
          occurrences env ~loc ~unsupported ~scope ~pattern:tallying_item
            ~data:counter tallying_where
        end
  end

let replacing env ~unsupported (clause: replacing) =
  let loc = ~@clause in
  match ~&clause with
  | ReplacingCharacters { replacement; where } ->
      let* replacement = operand env ~loc replacement in
      let+ op =
        operation env ~loc ~unsupported where (Inspect_characters replacement)
      in
      [op]
  | ReplacingRange (range, specs) ->
      let scope = match range with
        | ReplaceAll -> Inspect_all
        | ReplaceLeading -> Inspect_leading
        | ReplaceFirst -> Inspect_first
      in
      map_list specs ~f:begin fun { replacing_item; replacing_by;
                                    replacing_where } ->
        let* data = operand env ~loc replacing_by in
        occurrences env ~loc ~unsupported ~scope ~pattern:replacing_item ~data
          replacing_where
      end

let converting env ~loc ~unsupported { converting_from; converting_to;
                                       converting_where } =
  let* from = operand env ~loc converting_from
  and* into = operand env ~loc converting_to in
  let+ op =
    operation env ~loc ~unsupported converting_where @@
    Inspect_conversion { from; into }
  in
  [op]

(** Translates an INSPECT statement into one statement per phrase (TALLYING
    and REPLACING phrases are applied one after the other). *)
let translate env (stmt: inspect_stmt with_loc) =
  let loc = ~@stmt in
  let unsupported = Unsupported { stuff = Statement (Inspect ~&stmt); loc } in
  let inspect inspect_mode operations =
    let+ inspected =
      Expr.resolve_data_reference env (Ident ~&stmt.inspect_item &@ loc)
    and+ inspect_operations = operations in
    IR_inspect { inspected;
                 inspection = { inspect_mode; inspect_operations } } &@ loc
  in
  let tallying l =
    Result.map List.concat @@ map_list l ~f:(tallying env ~loc ~unsupported)
  and replacing l =
    Result.map List.concat @@ map_list l ~f:(replacing env ~unsupported) in
  match ~&stmt.inspect_spec with
  | InspectTallying t ->
      let+ s = inspect Inspect_tallying (tallying t) in
      [s]
  | InspectReplacing r ->
      let+ s = inspect Inspect_replacing (replacing r) in
      [s]
  | InspectBoth (t, r) ->
      let+ s1 = inspect Inspect_tallying (tallying t)
      and+ s2 = inspect Inspect_replacing (replacing r) in
      [s1; s2]
  | InspectConverting c ->
      let+ s = inspect Inspect_converting (converting env ~loc ~unsupported c) in
      [s]
