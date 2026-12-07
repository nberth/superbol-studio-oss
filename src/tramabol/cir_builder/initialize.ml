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

(** Category of elementary items, or [None] for those that are never
    initialized. *)
let category: Cobol_data.Types.usage -> Cobol_ptree.init_data_category option =
  function
  | Alphanumeric { picture = { category = Alphabetic _; _ }; _ } ->
      Some InitCategoryAlphabetic
  | Alphanumeric { picture; _ } when Cobol_data.Picture.is_edited picture ->
      Some InitCategoryAlphanumericEdited
  | Alphanumeric _ ->
      Some InitCategoryAlphanumeric
  | Display_numeric { picture; _ } when Cobol_data.Picture.is_edited picture ->
      Some InitCategoryNumericEdited
  | Display_numeric _ | Binary _ | Packed_decimal _
  | Float_binary _ | Float_decimal _
  | Float_extended | Float_long | Float_short ->
      Some InitCategoryNumeric
  | National picture when Cobol_data.Picture.is_edited picture ->
      Some InitCategoryNationalEdited
  | National _ ->
      Some InitCategoryNational
  | Bit _ ->
      Some InitCategoryBoolean
  | Pointer _ ->
      Some InitCategoryDataPointer
  | Function_pointer _ ->
      Some InitCategoryFunctionPointer
  | Procedure_pointer ->
      Some InitCategoryProcedurePointer
  | Program_pointer _ ->
      Some InitCategoryProgramPointer
  | Object_reference _ ->
      Some InitCategoryObjectReference
  | Index ->
      None

let default_value: Cobol_ptree.init_data_category -> _ = function
  | InitCategoryAlphabetic
  | InitCategoryAlphanumeric
  | InitCategoryAlphanumericEdited ->
      Some Cobol_data.Types.Space_value
  | InitCategoryNumeric
  | InitCategoryNumericEdited ->
      Some Cobol_data.Types.Zero_value
  | _ ->
      None

(** Elementary items of [field] with their categories, in order.  Fillers
    have no qualified name. *)
let elementary_items (field: Cobol_data.Types.field_definition with_loc) =
  let rec aux acc (field: Cobol_data.Types.field_definition with_loc) =
    match ~&field.field_layout with
    | _ when ~&field.field_redefines <> None ->
        acc
    | Elementary_field { usage; _ } ->
        (match category usage with
         | Some c -> (field, c) :: acc
         | None -> acc)
    | Struct_field { subfields } ->
        NEL.fold_left acc subfields ~f:begin fun acc item ->
          match ~&item with
          | Cobol_data.Types.Field f -> aux acc (f &@<- item)
          | Cobol_data.Types.Table t -> aux acc t.table_field
        end
  in
  List.rev (aux [] field)

(** One list of indexes per occurrence in [ranges]. *)
let rec occurrences ~builder ~loc ~unsupported = function
  | [] ->
      Ok [[]]
  | Fixed_range { max; _ } :: ranges ->
      let* tails = occurrences ~builder ~loc ~unsupported ranges in
      let+ rev_indexes =
        List.fold_left begin fun acc i ->
          let+ index =
            Literal.create ~builder
              (Cobol_data.Types.Integer_value (Z.of_int i) &@ loc)
          and+ acc in
          index :: acc
        end (Ok []) (List.init max succ)
      in
      List.concat_map (fun i -> List.map (List.cons i) tails) @@
      List.rev rev_indexes
  | Depending_range _ :: _ ->
      error unsupported

let constant_source ~loc f =
  { data_field = Constant_field f; data_ref_loc = loc; data_refmod = None }

(** Source of the initialization of an elementary item, if any. *)
let source env ~loc ~(stmt: initialize_stmt) ~category ~initial_value =
  let replacing =
    List.find_opt (fun r -> r.init_replacing_category = category)
      stmt.init_replacings
  in
  match stmt.init_category, initial_value, replacing with
  | Some InitAll, Some v, _ ->
      Ok (Some (constant_source ~loc v))
  | Some InitCategory c, Some v, _ when c = category ->
      Ok (Some (constant_source ~loc v))
  | _, _, Some { init_replacing_replacement_item = item; _ } ->
      Result.map Option.some @@ Expr.resolve_data_reference env (item &@ loc)
  | _ when stmt.init_to_default ||
           (stmt.init_category = None && stmt.init_replacings = []) ->
      begin match default_value category with
        | Some v ->
            let+ f = Literal.immediate ~builder:env.builder (v &@ loc) in
            Some (constant_source ~loc f)
        | None ->
            error @@ Unsupported { stuff = Default_initialization category;
                                   loc }
      end
  | _ ->
      Ok None

let translate_item env ~loc ~stmt (i: ident) =
  let unsupported = Unsupported { stuff = Statement (Initialize stmt); loc } in
  match i with
  | { ident_base = QualIdent { ident_data_ref = { resolved = Ok Data_field
                                                      { def; _ }; _ };
                               ident_subscripts };
      ident_refmod = None } ->
      let* leading_indexes =
        List.fold_left begin fun acc s ->
          let+ index = Expr.resolve_subscript env s and+ acc in
          index :: acc
        end (Ok []) ident_subscripts
      in
      let leading_indexes = List.rev leading_indexes in
      List.fold_left begin fun acc (field, category) ->
        let* rev_moves = acc in
        match ~&field.Cobol_data.Types.field_qualname with
        | None when stmt.init_filler ->
            error unsupported
        | None ->
            Ok rev_moves
        | Some qn ->
            let* access = Env.lookup_named_field qn env in
            let base = access.access_field in
            let initial_value = base.fixed_field_info.field_initial_value in
            let* source = source env ~loc ~stmt ~category ~initial_value in
            match source with
            | None ->
                Ok rev_moves
            | Some source ->
                let ranges = access.access_ranges in
                let* occurrences =
                  occurrences ~builder:env.builder ~loc ~unsupported @@
                  EzList.drop (List.length leading_indexes) ranges
                in
                let targets =
                  List.map begin fun indexes ->
                    let { field_ref; field_ref_loc } =
                      Expr.table_field_reference ~loc ranges
                        (leading_indexes @ indexes) base
                    in
                    { data_field = field_ref; data_ref_loc = field_ref_loc;
                      data_refmod = None }
                  end occurrences
                in
                (* INITIALIZE behaves as a series of separate MOVEs, so the
                   source is evaluated again for every target. *)
                Ok (List.rev_map begin fun target ->
                    IR_move { source; target } &@ loc
                  end targets @ rev_moves)
      end (Ok []) (elementary_items def)
  | _ ->
      error unsupported

(** Translates an INITIALIZE statement into a sequence of moves. *)
let translate env (stmt: initialize_stmt with_loc) =
  let loc = ~@stmt in
  let+ rev_moves =
    List.fold_left begin fun acc i ->
      let+ moves = translate_item env ~loc ~stmt:~&stmt i and+ acc in
      moves @ acc
    end (Ok []) ~&stmt.init_items
  in
  List.rev rev_moves
