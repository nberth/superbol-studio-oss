(**************************************************************************)
(*                                                                        *)
(*                        SuperBOL OSS Studio                             *)
(*                                                                        *)
(*  Copyright (c) 2022-2026 OCamlPro SAS                                  *)
(*                                                                        *)
(* All rights reserved.                                                   *)
(* This source code is licensed under the GNU Affero General Public       *)
(* License version 3 found in the LICENSE.md file in the root directory   *)
(* of this source tree.                                                   *)
(*                                                                        *)
(**************************************************************************)

(** Tool [superbol_cobol_references] ([#cobolReferences] in prompts): where
    a data item, paragraph, or section of a COBOL program is defined and
    used. *)

open Lsp.Types
open Cobol_lsp
open Cobol_lsp.Types
open Lm_tools_types
open Tool
open Cobol_common.Srcloc.INFIX

(** [parse_qualname text] reads a possibly qualified name, e.g. [A IN B OF
    C]. *)
let parse_qualname text : Cobol_ptree.qualname =
  let words =
    String.split_on_char ' ' (String.map (function '\t' | '\n' -> ' ' | c -> c)
        text) |>
    List.filter (( <> ) "")
  in
  let name w = w &@ Cobol_common.Srcloc.dummy in
  let rec qualname = function
    | [w] ->
        Cobol_ptree.Name (name w)
    | w :: sep :: (_ :: _ as rest)
      when List.mem (String.uppercase_ascii sep) ["IN"; "OF"] ->
        Qual (name w, qualname rest)
    | _ ->
        fail "Invalid name %S: expected a name, possibly qualified, as in \
              `WS-AMOUNT IN WS-REC`." text
  in
  qualname words

let qualname_to_string qn =
  Pretty.to_string "%a" Cobol_ptree.pp_qualname qn |>
  String.split_on_char '\n' |> List.map String.trim |> String.concat " "

type found =
  {
    cu_name: string;
    kind: string;
    full_qn: Cobol_ptree.qualname;
    definitions: Location.t list;
    description: string list;        (** lines describing a data item, if any *)
    group: bool;                                     (** whether a group item *)
    uses: Cobol_common.Srcloc.srcloc list;
  }

(** Lines of the plain text description of the data item [qn] of [cu]. *)
let describe_data_definition qn (cu: Cobol_unit.Types.cobol_unit) =
  match Cobol_unit.Resolver_map.find qn cu.unit_data.data_items.named with
  | def ->
      Pretty.to_string "@[<v>%a@]"
        Data_info_printer.pp_plain_description def |>
      String.split_on_char '\n' |>
      List.map String.trim |>
      List.filter (( <> ) "")
  | exception (Not_found | Cobol_unit.Resolver_map.Ambiguous _) ->
      []

let is_group_item qn (cu: Cobol_unit.Types.cobol_unit) =
  match Cobol_unit.Resolver_map.find qn cu.unit_data.data_items.named with
  | Data_field { def = { payload = { field_layout = Struct_field _; _ }; _ };
                 _ } -> true
  | _ | exception (Not_found | Cobol_unit.Resolver_map.Ambiguous _) -> false

let describe_data_item qn (cu: Cobol_unit.Types.cobol_unit) =
  match Cobol_unit.Resolver_map.find qn cu.unit_data.data_items.named with
  | Data_field _ -> "data item"
  | Data_renaming _ -> "renaming (level 66)"
  | Data_condition _ -> "condition-name (level 88)"
  | Table_index _ -> "table index"
  | exception (Not_found | Cobol_unit.Resolver_map.Ambiguous _) -> "data item"

let describe_procedure qn (cu: Cobol_unit.Types.cobol_unit) =
  match Cobol_unit.Procedure.find qn cu.unit_procedure with
  | Paragraph _ -> "paragraph"
  | Section _ -> "section"
  | exception (Not_found | Cobol_unit.Resolver_map.Ambiguous _) -> "procedure"

(** [resolve_in_unit loc_translator qn cu refs] looks [qn] up in [cu]: as a
    data name first, and then as a procedure name. *)
let resolve_in_unit loc_translator qn (cu: Cobol_unit.Types.cobol_unit) refs =
  let cu_name = ~&(cu.unit_name) in
  let found ~kind ~definitions ?(description = []) ?(group = false) ~uses
      full_qn =
    Ok { cu_name; kind; full_qn; definitions; description; group; uses }
  in
  match References.resolve_data_qn qn cu with
  | Ok full_qn ->
      found full_qn
        ~kind:(describe_data_item full_qn cu)
        ~definitions:(References.data_definition loc_translator
                        ~allow_notifications:false full_qn cu)
        ~description:(describe_data_definition full_qn cu)
        ~group:(is_group_item full_qn cu)
        ~uses:(match refs with
            | None -> []
            | Some refs -> References.data_references refs full_qn)
  | Error data_error ->
      match References.resolve_proc_qn qn cu with
      | Ok full_qn ->
          found full_qn
            ~kind:(describe_procedure full_qn cu)
            ~definitions:(References.proc_definition loc_translator
                            ~allow_notifications:false full_qn cu)
            ~uses:(match refs with
                | None -> []
                | Some refs -> References.proc_references refs full_qn)
      | Error proc_error ->
          Error (cu_name, match data_error, proc_error with
            | Ambiguous _ as e, _ | _, (Ambiguous _ as e) -> e
            | Unknown, Unknown -> References.Unknown)

let render_references env ~doc ~loc_translator ppf
    { cu_name; kind; full_qn; definitions; description; group; uses } =
  let registry = env.registry in
  let project = doc.Document.project in
  let source_line = source_line env in
  let main_path = display_path registry (Document.uri doc) in
  let line_of (loc: Location.t) =
    let path = display_path registry loc.uri in
    path, loc.range.start.line,
    source_line ~project loc.uri loc.range.start.line
  in
  let pp_line ppf (path, n, text) = Fmt.pf ppf "%s:%d: %s@\n" path (n + 1) text in
  Fmt.pf ppf "%s %s, in program %s (lines are 1-based).@\n"
    (String.capitalize_ascii kind) (qualname_to_string full_qn) cu_name;
  (match List.map line_of definitions with
   | [] -> ()
   | defs -> Fmt.pf ppf "Definition:@\n%a" Fmt.(list ~sep:nop pp_line) defs);
  (match description with
   | [] -> ()
   | lines -> Fmt.pf ppf "Description:@\n%a"
                Fmt.(list ~sep:nop (string ++ any "@\n")) lines);
  let uses =
    List.map (fun loc -> line_of (loc_translator.Position.location_of_srcloc loc))
      uses |>
    (* Several uses on a line show up once. *)
    List.sort_uniq (fun (p1, n1, _) (p2, n2, _) ->
        Stdlib.compare (p1 <> main_path, p1, n1) (p2 <> main_path, p2, n2))
  in
  let in_program, in_copybooks =
    List.partition (fun (p, _, _) -> p = main_path) uses in
  let shown = ref 0 in
  let pp_lines ppf lines =
    List.iter (fun l ->
        if !shown < max_output_lines then begin
          incr shown; pp_line ppf l
        end) lines
  in
  (match uses with
   | [] ->
       Fmt.pf ppf "No uses.@\n"
   | _ ->
       let n = List.length uses in
       Fmt.pf ppf "Used on %d %s:@\n%a" n (plural n "line") pp_lines in_program);
  (match in_copybooks with
   | [] -> ()
   | lines ->
       Fmt.pf ppf "Of which in copybooks, that other programs may include as \
                   well, so that changing these lines may affect them:@\n%a"
         pp_lines lines);
  let omitted = List.length uses - !shown in
  if omitted > 0 then
    Fmt.pf ppf "... %d more %s omitted.@\n" omitted (plural omitted "line");
  if group then
    Fmt.pf ppf "Uses of its subordinate items are not included: look them up \
                by name (see `cobolOutline` for their names).@\n"

let references env args =
  let uri = required_file_uri env.registry args in
  let name = match string_arg "name" args with
    | None | Some "" -> fail "No name was given."
    | Some n -> n
  in
  let qn = parse_qualname name in
  let doc, Cobol_typeck.Outputs.{ group; artifacts = { references }; _ } =
    checked_doc env uri in
  let registry = env.registry in
  let path = display_path registry uri in
  let units = CUs.elements group in
  let program_names = List.map (fun cu -> ~&(~&cu.Cobol_unit.Types.unit_name)) units in
  let units =
    match string_arg "program" args with
    | None ->
        units
    | Some p ->
        match List.filter (fun cu ->
            String.uppercase_ascii ~&(~&cu.Cobol_unit.Types.unit_name) =
            String.uppercase_ascii p) units with
        | [] ->
            fail "No program %S in %s; its programs are: %s." p path
              (String.concat ", " program_names)
        | us -> us
  in
  let rootdir = Project.(string_of_rootdir @@ rootdir doc.project) in
  let loc_translator =
    Position.loc_translator ~rootdir (Document.uri doc) in
  let results =
    List.map (fun cu ->
        resolve_in_unit loc_translator qn ~&cu
          (Option.map snd @@
           try Some (CUMap.find_by_name ~&(~&cu.unit_name) references)
           with Not_found -> None))
      units
  in
  let found = List.filter_map Result.to_option results in
  let ambiguous =
    List.filter_map (function
        | Error (cu_name, References.Ambiguous qns) -> Some (cu_name, qns)
        | _ -> None) results
  in
  let pp_ambiguous ppf (cu_name, qns) =
    Fmt.pf ppf "%S is ambiguous in program %s; qualify it as one of:@\n%a"
      name cu_name
      Fmt.(list ~sep:nop (fun ppf qn ->
          Fmt.pf ppf "- %s@\n" (qualname_to_string qn)))
      (Cobol_common.Basics.NEL.to_list qns)
  in
  match found, ambiguous with
  | [], [] ->
      fail "No data item, paragraph or section named %S in %s.  Use \
            `cobolOutline` or `cobolSymbol` to find the right name." name path
  | [], _ ->
      fail "%a" Fmt.(list ~sep:nop pp_ambiguous) ambiguous
  | found, ambiguous ->
      let buf = Buffer.create 4096 in
      let ppf = Fmt.with_buffer buf in
      List.iteri (fun i f ->
          if i > 0 then Fmt.pf ppf "@\n";
          render_references env ~doc ~loc_translator ppf f) found;
      List.iter (Fmt.pf ppf "@\n%a" pp_ambiguous) ambiguous;
      Fmt.flush ppf ();
      Buffer.contents buf

let definition ~with_editor =
  {
    name = "superbol_cobol_references";
    display_name = "COBOL References";
    reference_name = "cobolReferences";
    icon = "$(references)";
    user_description = "Where a data item, paragraph, or section of a COBOL \
                        program is defined and used.";
    model_description = "Find where a data item (or condition-name, renaming, \
                         table index), paragraph, or section of a COBOL \
                         program is defined and used, as resolved by the \
                         SuperBOL language server: unlike a text search, it \
                         skips comments and items of the same name in other \
                         programs or groups, and finds the uses brought in by \
                         copybooks.  Gives the fully qualified name and kind of \
                         what the name designates, and the 1-based line and \
                         text of its definition and of every line that uses \
                         it.  For data items, it also gives their section \
                         (e.g. LINKAGE), PICTURE and USAGE, size, position in \
                         their record, OCCURS, and REDEFINES, so that there is \
                         no need to read the DATA DIVISION to know whether a \
                         change fits.  Uses of a group item include its uses \
                         as a qualifier (e.g. `X IN GROUP`).  Use it before \
                         changing or removing an item, to know what depends on \
                         it.  It only covers the program in the given file and \
                         the copybooks it includes, not other programs.  When \
                         a name is ambiguous, the tool lists the qualified \
                         names to choose from.";
    input_schema = single_file_schema ~with_editor [
        "name", "string",
        "Name of the data item, paragraph, or section, possibly qualified as \
         in COBOL, e.g. `WS-AMOUNT IN WS-REC`, or `PARA-1 IN SECTION-A`.";
        "program", "string",
        "Name of the program (PROGRAM-ID) to search, when the file holds \
         several.  Defaults to every program of the file.";
      ] ~required:["name"];
  }
