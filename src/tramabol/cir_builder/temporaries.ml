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

(** Hidden fields.  The translation of a statement uses them to hold values
    across the IR statements it gives.

    Every temporary lies in a WORKING-STORAGE record of its own, so it needs
    no offset nor size computation besides its own.  Its name starts with a
    hyphen, so it cannot clash with any name of the program.  It is not in
    the map of named fields.

    A temporary is only live within the IR statements that translate a
    single COBOL statement, which never contain a call nor a PERFORM; so
    temporaries are shared by every statement of the program, and by every
    activation of a recursive program.  Should a temporary ever need to hold
    a value across a call, or should activations run concurrently, it would
    have to move to LOCAL-STORAGE, allocated per activation.

    The temporaries allocated so far are an immutable value, that the
    translation of the procedure threads along with the labels it reserves:
    functions that may allocate a temporary return the updated value. *)

open Cobol_data.Types
open Cir_types
open Types

open Syntax

(* --- *)

let empty =
  {
    next_temporary = 1;
    rev_temporary_records = [];
    value_temporaries = [];
    flag = None;
  }

(** Records of the temporaries allocated so far, in allocation order. *)
let records temporaries =
  List.rev temporaries.rev_temporary_records

let hidden_qualname temporaries ~loc =
  let n = temporaries.next_temporary in
  Cobol_ptree.Name (Printf.sprintf "-TMP-%d" n &@ loc) &@ loc,
  { temporaries with next_temporary = succ n }

(** Allocates a field with the given [layout] and [size], in a record of its
    own. *)
let allocate ~builder temporaries ~loc ~layout ~size =
  let qualname, temporaries = hidden_qualname temporaries ~loc in
  let field_definition =
    { field_qualname = Some qualname;
      field_leading_ranges = [];
      field_offset = Cobol_data.Memory.no_offset;
      field_size = size;
      field_size_max = size;
      field_layout = layout;
      field_length_variability = Fixed_length;
      field_conditions = [];
      field_redefines = None;
      field_redefinitions = [];
      field_has_definition_issues = false } &@ loc
  in
  let record_definition =
    { record_name = Pretty.to_string "%a" Cobol_ptree.pp_qualname ~&qualname;
      record_storage = Working_storage;
      record_item = Field ~&field_definition &@ loc;
      record_renamings = [] }
  in
  let* record = builder.create_record_data record_definition in
  let+ field = builder.create_field_from_definition field_definition record in
  Field_in_memory {
    field = Fixed_field field;
    field_info = { field_definition; field_initial_value = None };
  },
  { temporaries with
    rev_temporary_records = record :: temporaries.rev_temporary_records }

(** Layout of a temporary that holds a copy of a field with the given
    layout.  A group becomes a group of the same size, with a single
    alphanumeric subfield.  Moving from it is thus still a group move. *)
let copy_layout ~builder ~loc ~size = function
  | Elementary_field { usage; init_value = _ } ->
      Elementary_field { usage; init_value = None }
  | Struct_field _ ->
      let bytes = builder.memory_size_in_bytes size in
      let filler =
        { field_qualname = None;
          field_leading_ranges = [];
          field_offset = Cobol_data.Memory.no_offset;
          field_size = size;
          field_size_max = size;
          field_layout =
            Elementary_field {
              usage = Alphanumeric {
                  picture = Cobol_data.Picture.alphanumeric ~size:bytes;
                  size = bytes };
              init_value = None };
          field_length_variability = Fixed_length;
          field_conditions = [];
          field_redefines = None;
          field_redefinitions = [];
          field_has_definition_issues = false }
      in
      Struct_field { subfields = NEL.one (Field filler &@ loc) }

(** A temporary that can hold a copy of any value of the field with the given
    definition.  A statement that needs several copies of the same definition
    at once uses distinct [slot]s, numbered from [0].  Returns the temporary,
    and the updated [temporaries]. *)
let value_like ~builder temporaries ~slot
    (def: field_definition Cobol_common.Srcloc.with_loc) =
  let slots =
    Option.value ~default:[] @@
    List.assq_opt def temporaries.value_temporaries
  in
  match List.assoc_opt slot slots with
  | Some field ->
      Ok (field, temporaries)
  | None ->
      let loc = ~@def and size = ~&def.field_size in
      let layout = copy_layout ~builder ~loc ~size ~&def.field_layout in
      let+ field, temporaries =
        allocate ~builder temporaries ~loc ~layout ~size in
      field,
      { temporaries with
        value_temporaries =
          (def, (slot, field) :: slots) ::
          List.filter (fun (d, _) -> d != def) temporaries.value_temporaries }

(** The flag that records whether a split statement raised an exception.  It
    is an unsigned one-digit numeric field, which holds [0] or [1].  Returns
    the flag, and the updated [temporaries]. *)
let flag ~builder temporaries ~loc =
  match temporaries.flag with
  | Some field ->
      Ok (field, temporaries)
  | None ->
      let layout =
        Elementary_field {
          usage = Display_numeric {
              picture = Cobol_data.Picture.digits 1;
              sign = Display_unsigned };
          init_value = None }
      in
      let+ field, temporaries =
        allocate ~builder temporaries ~loc ~layout
          ~size:Cobol_data.Memory.byte_size
      in
      field, { temporaries with flag = Some field }

(** The decimal register that holds the result of an expression between its
    evaluation and its stores.  All statements share this single register. *)
let decimal_register: decimal_register = 0
