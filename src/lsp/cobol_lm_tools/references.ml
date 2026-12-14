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

(** [render_references env ~doc ~loc_translator ~seen ~shown ?brief ppf found]
    prints [found] in [doc].  Lines of copybooks in [seen] are not printed
    again, and those printed are added to it; [shown] counts the lines printed
    so far, up to [max_output_lines].  With [brief], the description of the
    item is left out, as given for another program. *)
let render_references env ~doc ~loc_translator ~seen ~shown ?(brief = false)
    ppf { cu_name; kind; full_qn; definitions; description; group; uses } =
  let registry = env.registry in
  let source_line = source_line env in
  let main_path = display_path registry (Document.uri doc) in
  let line_of (loc: Location.t) =
    let path = display_path registry loc.uri in
    path, loc.range.start.line,
    source_line loc.uri loc.range.start.line
  in
  let pp_line ppf (path, n, text) = Fmt.pf ppf "%s:%d: %s@\n" path (n + 1) text in
  if brief then
    Fmt.pf ppf "In program %s (%s), as %s:@\n"
      cu_name main_path (qualname_to_string full_qn)
  else begin
    Fmt.pf ppf "%s %s, in program %s (lines are 1-based).@\n"
      (String.capitalize_ascii kind) (qualname_to_string full_qn) cu_name;
    (match List.map line_of definitions with
     | [] -> ()
     | defs -> Fmt.pf ppf "Definition:@\n%a" Fmt.(list ~sep:nop pp_line) defs);
    (match description with
     | [] -> ()
     | lines -> Fmt.pf ppf "Description:@\n%a"
                  Fmt.(list ~sep:nop (string ++ any "@\n")) lines)
  end;
  let uses =
    List.map (fun loc -> line_of (loc_translator.Position.location_of_srcloc loc))
      uses |>
    (* Several uses on a line show up once. *)
    List.sort_uniq (fun (p1, n1, _) (p2, n2, _) ->
        Stdlib.compare (p1 <> main_path, p1, n1) (p2 <> main_path, p2, n2))
  in
  let in_program, in_copybooks =
    List.partition (fun (p, _, _) -> p = main_path) uses in
  let in_copybooks, already_shown =
    List.partition (fun (p, n, _) -> not (Hashtbl.mem seen (p, n)))
      in_copybooks in
  List.iter (fun (p, n, _) -> Hashtbl.replace seen (p, n) ()) in_copybooks;
  let omitted = ref 0 in
  let pp_lines ppf lines =
    List.iter (fun l ->
        if !shown < max_output_lines then begin
          incr shown; pp_line ppf l
        end else incr omitted) lines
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
  (match already_shown with
   | [] -> ()
   | lines ->
       let n = List.length lines in
       Fmt.pf ppf "And on %d %s of copybooks already shown above.@\n"
         n (plural n "line"));
  if !omitted > 0 then
    Fmt.pf ppf "... %d more %s omitted.@\n" !omitted (plural !omitted "line");
  if group && not brief then
    Fmt.pf ppf "Uses of its subordinate items are not included: look them up \
                by name (see `cobolOutline` for their names).@\n"

(** Maximum number of other programs whose analyses [cobolReferences] restores
    by default, for items defined in copybooks.  Restoring an analysis from the
    cache takes about 6ms for a program of 4,000 lines, and 30ms for one of
    20,000 lines, so that the size of the output is usually what limits it. *)
let default_max_programs = 50

(** The analysis of [file]: that of the document if open, or else the one held
    in the cache, if any.  Files are never analyzed, and no document is
    opened. *)
let restored_analysis env file =
  let uri = Lsp.Uri.of_path file in
  let checked doc =
    match Document.checked doc with
    | checked -> Some (doc, checked)
    | exception Document.(Copybook _ | Unparseable _) -> None
  in
  match find_doc env.registry uri with
  | Some doc ->
      checked doc
  | None ->
      match Project.SET.for_ ~uri env.registry.projects with
      | exception Not_found ->
          None
      | project ->
          match Project_cache.read_source_file project file with
          | exception Sys_error _ ->
              None
          | text ->
              let doc =
                DidOpenTextDocumentParams.create ~textDocument:
                  (TextDocumentItem.create ~uri ~languageId:"cobol" ~version:0
                     ~text)
              in
              Option.bind
                (Project_cache.load_document ~project
                   ~params:env.registry.params ~doc)
                checked

(** [in_other_program ~def ~qns doc checked] looks up, in the program [doc], the
    item defined at location [def] in a copybook, under any of the names [qns].
    Also gives the location translator of [doc]. *)
let in_other_program ~(def: Location.t) ~qns doc
    Cobol_typeck.Outputs.{ group; artifacts = { references }; _ } =
  let canonical = Superbol_cache.Witness.canonical_path in
  let def_file = canonical (Utils.path_of_uri def.uri) in
  let rootdir = Project.(string_of_rootdir @@ rootdir doc.Document.project) in
  let loc_translator =
    Position.loc_translator ~rootdir (Document.uri doc) in
  let same_definition (l: Location.t) =
    l.range.start.line = def.range.start.line &&
    canonical (Utils.path_of_uri l.uri) = def_file
  in
  loc_translator,
  List.find_map begin fun cu ->
    let refs =
      Option.map snd @@
      try Some (CUMap.find_by_name ~&(~&cu.Cobol_unit.Types.unit_name)
                  references)
      with Not_found -> None
    in
    List.find_map begin fun qn ->
      match resolve_in_unit loc_translator qn ~&cu refs with
      | Ok found when List.exists same_definition found.definitions ->
          Some found
      | Ok _ | Error _ ->
          None
    end qns
  end (CUs.elements group)

(** Uses in the other programs that include the copybook that defines [found],
    if it is defined in one.  Tells whether it is. *)
let render_in_other_programs env ~doc ~qn ~seen ~shown ~max_programs ppf
    (found: found) =
  let registry = env.registry in
  let canonical = Superbol_cache.Witness.canonical_path in
  let main_file = canonical (Utils.path_of_uri (Document.uri doc)) in
  match found.definitions with
  | [] ->
      false
  | def :: _ when
      canonical (Utils.path_of_uri def.uri) = main_file ->
      false
  | def :: _ ->
      let copybook = canonical (Utils.path_of_uri def.uri) in
      let others =
        Server.workspace_links registry |>
        List.filter_map begin fun (file, (l: Workspace_links.t)) ->
          if canonical file <> main_file &&
             Array.exists (fun (c: Workspace_links.copy) ->
                 c.found && canonical c.copybook = copybook) l.copies
          then Some file else None
        end |>
        List.sort_uniq compare
      in
      let display file = display_path registry (Lsp.Uri.of_path file) in
      let copybook_path = display_path registry def.uri in
      (match List.length others with
       | 0 -> Fmt.pf ppf "@\nIt is defined in copybook %s, that no other \
                          analyzed program includes.@\n" copybook_path
       | 1 -> Fmt.pf ppf "@\nIt is defined in copybook %s, that 1 other \
                          analyzed program includes.@\n" copybook_path
       | n -> Fmt.pf ppf "@\nIt is defined in copybook %s, that %d other \
                          analyzed programs include.@\n" copybook_path n);
      let rec take n = function
        | x :: l when n > 0 -> let l, r = take (n - 1) l in x :: l, r
        | l -> [], l
      in
      let looked_at, left = take max_programs others in
      let not_restored, not_found, not_shown =
        List.fold_left begin fun (not_restored, not_found, not_shown) file ->
          if !shown >= max_output_lines then
            not_restored, not_found, file :: not_shown
          else
            match restored_analysis env file with
            | None ->
                file :: not_restored, not_found, not_shown
            | Some (other_doc, checked) ->
                match
                  in_other_program ~def ~qns:[found.full_qn; qn]
                    other_doc checked
                with
                | loc_translator, Some found ->
                    Fmt.pf ppf "@\n";
                    render_references env ~doc:other_doc ~loc_translator ~seen
                      ~shown ~brief:true ppf found;
                    not_restored, not_found, not_shown
                | _, None ->
                    not_restored, file :: not_found, not_shown
        end ([], [], []) looked_at
      in
      let pp_files = Fmt.(list ~sep:comma string) in
      if not_restored <> [] then
        Fmt.pf ppf "@\nNot looked at, as their analyses are not cached \
                    (any more): %a.@\n" pp_files
          (List.rev_map display not_restored);
      if not_found <> [] then
        Fmt.pf ppf "@\nNot found in %a, e.g. as COPY ... REPLACING renames \
                    it there.@\n" pp_files (List.rev_map display not_found);
      if not_shown <> [] then
        Fmt.pf ppf "@\nNot shown, as the output is full (call this tool on \
                    these files to see their uses): %a.@\n"
          pp_files (List.rev_map display not_shown);
      if left <> [] then
        Fmt.pf ppf "@\nNot looked at, beyond `maxPrograms` (%d): %a.@\n"
          max_programs pp_files (List.map display left);
      true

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
      let max_programs =
        Option.value ~default:default_max_programs
          (int_arg "maxPrograms" args) |> max 0 in
      let buf = Buffer.create 4096 in
      let ppf = Fmt.with_buffer buf in
      let seen = Hashtbl.create 17 and shown = ref 0 in
      let in_copybook = ref false in
      List.iteri begin fun i (f: found) ->
        if i > 0 then Fmt.pf ppf "@\n";
        render_references env ~doc ~loc_translator ~seen ~shown ppf f;
        if render_in_other_programs env ~doc ~qn ~seen ~shown ~max_programs
            ppf f
        then in_copybook := true
      end found;
      List.iter (Fmt.pf ppf "@\n%a" pp_ambiguous) ambiguous;
      if !in_copybook then
        pp_coverage ~with_editor:env.with_editor ppf registry;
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
                         it.  When the item is defined in a copybook, it also \
                         gives its uses in the other analyzed programs that \
                         include the copybook (up to `maxPrograms` of them), \
                         and tells how much of the workspace that covers.  \
                         When a name is ambiguous, the tool lists the \
                         qualified names to choose from.";
    input_schema = single_file_schema ~with_editor [
        "name", "string",
        "Name of the data item, paragraph, or section, possibly qualified as \
         in COBOL, e.g. `WS-AMOUNT IN WS-REC`, or `PARA-1 IN SECTION-A`.";
        "program", "string",
        "Name of the program (PROGRAM-ID) to search, when the file holds \
         several.  Defaults to every program of the file.";
        "maxPrograms", "integer",
        Fmt.str "For items defined in copybooks, maximum number of other \
                 programs to search (%d by default).  Searching them takes \
                 restoring their analyses, which may take a while on large \
                 programs." default_max_programs;
      ] ~required:["name"];
  }
