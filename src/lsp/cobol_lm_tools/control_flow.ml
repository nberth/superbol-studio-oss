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

(** Tool [superbol_cobol_control_flow] ([#cobolControlFlow] in prompts):
    control flow graphs of COBOL programs and sections. *)

open Cobol_lsp
open Lm_tools_types
open Tool

(** [render_cfg ~name ~path ~filename ~program_file cfg] renders [cfg];
    [program_file p] tells where the program [p] that a CALL names is defined,
    if known. *)
let render_cfg ~name ~path ~filename ~program_file cfg =
  let open Cobol_cfg.Types in
  (* The CFG builder escapes double quotes in the names of CALL and ENTRY
     nodes, for its DOT and JSON outputs: undo it here. *)
  let unescape = Str.global_replace (Str.regexp_string {|\"|}) {|"|} in
  let call_regexp = Str.regexp {|^CALL "\([^"]*\)"$|} in
  let node_name n =
    match n.typ with
    | Normal (_, name) | Split name -> name
    | External name ->
        let name = unescape name in
        if Str.string_match call_regexp name 0
        then match program_file (Str.matched_group 1 name) with
          | Some file -> Fmt.str "%s (defined in %s)" name file
          | None -> name
        else name
    | Entry (`Statement name | `Section name) -> unescape name
    | Collapsed names -> String.concat ", " (NEL.to_list names)
    | Entry `Point -> "Entry point"
    | Entry `Paragraph -> "Entry paragraph"
  in
  let lines n =
    Option.map (fun loc ->
        range_lines (Position.range_of_srcloc_in ~filename loc)) n.loc
  in
  (* Nodes without location (entry points, external nodes) come first. *)
  let compare_nodes a b =
    Stdlib.compare (lines a, a.id) (lines b, b.id)
  in
  let targets n kind =
    CFG.fold_succ_e (fun (_, e, t) acc -> if e = kind then t :: acc else acc)
      cfg n [] |>
    List.sort_uniq compare_nodes |>
    List.map node_name
  in
  let nodes =
    CFG.fold_vertex List.cons cfg [] |> List.sort compare_nodes in
  let buf = Buffer.create 4096 in
  let ppf = Fmt.with_buffer buf in
  Fmt.pf ppf "Control flow graph of %s in %s.  For each node (paragraph, \
              section, or entry point): the nodes it performs (PERFORM), goes to \
              (GO TO), and falls through to (continuing with the next node in \
              sequence); lines are 1-based.@\n" name path;
  List.iteri begin fun i n ->
    if i < max_output_lines then begin
      Fmt.pf ppf "%s%a" (node_name n)
        Fmt.(option (any " " ++ pp_lines)) (lines n);
      let clauses =
        List.filter_map (fun (kind, verb) ->
            match targets n kind with
            | [] -> None
            | ts -> Some (verb ^ " " ^ String.concat ", " ts))
          [Perform, "performs"; Go, "goes to"; FallThrough, "falls through to"]
      in
      (match clauses with
       | [] -> Fmt.pf ppf ": no successor (returns to its performer, or ends the \
                          run)"
       | cs -> Fmt.pf ppf ": %s" (String.concat "; " cs));
      Fmt.pf ppf "@\n"
    end
  end nodes;
  let total = List.length nodes in
  if total > max_output_lines then
    Fmt.pf ppf "... %d more nodes omitted.@\n" (total - max_output_lines);
  Fmt.flush ppf ();
  Buffer.contents buf

let control_flow env args =
  let uri = required_file_uri env.registry args in
  let doc, checked = checked_doc env uri in
  let registry = env.registry in
  let path = display_path registry uri in
  let names = Cobol_cfg.Builder.possible_cfgs_of_doc checked in
  let list_names names =
    String.concat "\n" (List.map (fun n -> "- " ^ n) names) in
  let program_names =
    List.filter (fun n -> not (String.contains n '(')) names in
  let name =
    match string_arg "name" args, program_names with
    | Some name, _ when List.mem name names ->
        name
    | Some name, _ ->
        fail "No control flow graph named %S in %s; available graphs are:\
              \n%s" name path (list_names names)
    | None, [name] ->
        name
    | None, _ ->
        fail "Several control flow graphs are available in %s; pick one with \
              `name`:\n%s" path (list_names names)
  in
  let cfg, _ =
    Cobol_cfg.Builder.make ~name checked
      ~options:(Cfg.cfg_options_of_json [])
  in
  let filename = Utils.path_of_uri (Document.uri doc) in
  (* Where called programs are, from the links of analyzed files. *)
  let program_file =
    let entries = lazy begin
      List.concat_map (fun (file, (l: Workspace_links.t)) ->
          List.map (fun (e: Workspace_links.entry) ->
              String.uppercase_ascii e.entry_name,
              display_path registry (Lsp.Uri.of_path file))
            (Array.to_list l.entries))
        (Server.workspace_links registry)
    end in
    fun p ->
      List.assoc_opt (String.uppercase_ascii (String.trim p))
        (Lazy.force entries)
  in
  render_cfg ~name ~path ~filename ~program_file cfg ^
  match List.filter (( <> ) name) names with
  | [] ->
      ""
  | others ->
      "Other graphs available in the same file (with `name`):\n" ^
      list_names others ^ "\n"

let definition ~with_editor =
  {
    name = "superbol_cobol_control_flow";
    display_name = "COBOL Control Flow";
    reference_name = "cobolControlFlow";
    icon = "$(type-hierarchy)";
    user_description = "Control flow between the paragraphs and sections of a \
                        COBOL program.";
    model_description = "Get the control flow graph of a COBOL program, or of \
                         one of its sections, between paragraphs and sections: \
                         for each one, which paragraphs or sections it \
                         PERFORMs, which it reaches with GO TO, and which it \
                         falls through to, with 1-based line ranges.  Use it \
                         to understand the overall logic of a program, or what \
                         may run before or after a given paragraph, without \
                         reading every statement.  When a file holds several \
                         programs, or to get the graph of one section, the \
                         tool lists the graph names that `name` accepts.";
    input_schema = single_file_schema ~with_editor [
        "name", "string",
        "Name of the graph: a program name, or a section name followed by its \
         program name in parentheses, e.g. `MAIN-SECTION (PAYROLL)`.  Defaults \
         to the program of the file, when it holds only one.";
      ];
  }
