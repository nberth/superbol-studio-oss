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

(** Tools on links between files: [superbol_cobol_copybook_users]
    ([#cobolCopybookUsers] in prompts) for the programs that include a
    copybook, and [superbol_cobol_callers] ([#cobolCallers] in prompts)
    for the programs that call a program. *)

open Cobol_lsp
open Lm_tools_types
open Tool

module LINKS = Workspace_links

let canonical = Superbol_cache.Witness.canonical_path

(** Prints lines given as [(path, line, text)], at most [max_output_lines] of
    them over all calls of the result of [line_printer ()]; [omitted ()] tells
    how many were not. *)
let line_printer () =
  let shown = ref 0 and omitted = ref 0 in
  (fun ppf ((path, n, text), suffix) ->
     if !shown < max_output_lines then begin
       incr shown;
       Fmt.pf ppf "%s:%d: %s%s@\n" path (n + 1) text suffix
     end else
       incr omitted),
  (fun () -> !omitted)

let pp_omitted ppf n =
  if n > 0 then Fmt.pf ppf "... %d more %s omitted.@\n" n (plural n "line")

(* Line [n] of [file], with its text. *)
let file_line env =
  let source_line = source_line env in
  fun file n ->
    let uri = Lsp.Uri.of_path file in
    display_path env.registry uri, n, source_line uri n

let copybook_users env args =
  let registry = env.registry in
  let uri = required_file_uri registry args in
  let path = display_path registry uri in
  let target = canonical (Utils.path_of_uri uri) in
  let links = Server.workspace_links registry in
  let file_line = file_line env in
  let pp_line, omitted = line_printer () in
  let buf = Buffer.create 4096 in
  let ppf = Fmt.with_buffer buf in
  let users =
    List.concat_map begin fun (file, (l: LINKS.t)) ->
      Array.to_list l.copies |>
      List.filter (fun (c: LINKS.copy) ->
          c.found && canonical c.copybook = target) |>
      List.map (fun c -> file, c)
    end links |>
    List.sort_uniq begin fun (f1, (c1: LINKS.copy)) (f2, (c2: LINKS.copy)) ->
      Stdlib.compare (f1, c1.program_line, c1.copy_file, c1.copy_line)
        (f2, c2.program_line, c2.copy_file, c2.copy_line)
    end
  in
  let own_links () =
    match List.find_opt (fun (f, _) -> canonical f = target) links with
    | Some (_, l) ->
        Some l
    | None ->
        match analyzed_doc env uri with
        | `Copybook ->
            None
        | `Program (doc, { ptree; _ }) ->
            let rootdir =
              Project.(string_of_rootdir @@ rootdir doc.project) in
            let filename = Utils.path_of_uri (Document.uri doc) in
            Some (LINKS.of_analysis ~rootdir ~filename
                    ~pplog:doc.artifacts.pplog ptree)
  in
  begin match users with
    | _ :: _ ->
        let programs =
          List.length (List.sort_uniq compare (List.map fst users)) in
        Fmt.pf ppf "Copybook %s is included by %d %s (lines are 1-based; each \
                    line is the COPY in the program that brings it in):@\n"
          path programs (plural programs "program");
        List.iter begin fun (file, (c: LINKS.copy)) ->
          pp_line ppf
            (file_line file c.program_line,
             if canonical c.copy_file = canonical file then ""
             else
               let p, n, _ = file_line c.copy_file c.copy_line in
               Fmt.str "  (through %s:%d, which includes it)" p (n + 1))
        end users;
        pp_omitted ppf (omitted ());
        pp_coverage ~with_editor:env.with_editor ppf registry
    | [] ->
        match own_links () with
        | None ->
            Fmt.pf ppf "No analyzed COBOL program includes copybook %s.@\n"
              path;
            pp_coverage ~with_editor:env.with_editor ppf registry
        | Some { copies = [||]; _ } ->
            Fmt.pf ppf "Program %s includes no copybooks.@\n" path
        | Some { copies; _ } ->
            Fmt.pf ppf "Copybooks that %s includes, in order (lines are \
                        1-based):@\n" path;
            (* Directives in the program come before those of the copybooks
               they bring in. *)
            let copies =
              List.stable_sort (fun (c1: LINKS.copy) (c2: LINKS.copy) ->
                  Stdlib.compare
                    (c1.program_line, canonical c1.copy_file <> target)
                    (c2.program_line, canonical c2.copy_file <> target))
                (Array.to_list copies)
            in
            List.iter begin fun (c: LINKS.copy) ->
              pp_line ppf
                (file_line c.copy_file c.copy_line,
                 if c.found
                 then "  -> " ^ display_path registry
                        (Lsp.Uri.of_path c.copybook)
                 else Fmt.str "  -> %s: not found in the copybook paths of \
                               the project (see `cobolSettings`)" c.copybook)
            end copies;
            pp_omitted ppf (omitted ())
  end;
  Fmt.flush ppf ();
  Buffer.contents buf

let normalize_program_name s = String.uppercase_ascii (String.trim s)

let callers env args =
  let registry = env.registry in
  let name = match string_arg "program" args with
    | None | Some "" -> fail "No program name was given."
    | Some n -> n
  in
  let key = normalize_program_name name in
  let is_key s = normalize_program_name s = key in
  let links = Server.workspace_links registry in
  let file_line = file_line env in
  let pp_line, omitted = line_printer () in
  let entries =
    List.concat_map (fun (file, (l: LINKS.t)) ->
        List.map (fun e -> file, e) (Array.to_list l.entries)) links
  in
  let calls =
    List.concat_map (fun (file, (l: LINKS.t)) ->
        List.map (fun c -> file, c) (Array.to_list l.calls)) links
  in
  let definitions =
    List.filter (fun (_, (e: LINKS.entry)) -> is_key e.entry_name) entries in
  let buf = Buffer.create 4096 in
  let ppf = Fmt.with_buffer buf in
  let pp_call ~what ppf (file, (c: LINKS.call)) =
    pp_line ppf
      (file_line c.call_file c.call_line,
       Fmt.str "  (%s%s)" (what c)
         (if canonical c.call_file = canonical file then ""
          else
            let p, n, _ = file_line file c.call_program_line in
            Fmt.str ", through the COPY at %s:%d" p (n + 1)))
  in
  (* Definitions *)
  (match definitions with
   | [] ->
       Fmt.pf ppf "No analyzed program or entry point is named %s.@\n" key
   | defs ->
       List.iter begin fun (file, (e: LINKS.entry)) ->
         let p, n, _ = file_line file e.entry_line in
         if e.entry_name = e.entry_program
         then Fmt.pf ppf "Program %s is defined in %s:%d.@\n"
             e.entry_name p (n + 1)
         else Fmt.pf ppf "%s is an entry point (ENTRY) of program %s, in \
                          %s:%d.@\n" e.entry_name e.entry_program p (n + 1)
       end defs);
  (* Callers *)
  let static_callers =
    List.filter (function
        | _, LINKS.{ target = Static t; _ } -> is_key t
        | _ -> false) calls
  in
  (match static_callers with
   | [] ->
       Fmt.pf ppf "No analyzed program calls %s with a literal name.@\n" key
   | cs ->
       Fmt.pf ppf "Called with a literal name by (lines are 1-based):@\n";
       List.iter (pp_call ppf ~what:(fun c -> "in program " ^ c.caller)) cs);
  let dynamic =
    List.filter (function _, LINKS.{ target = Dynamic _; _ } -> true
                        | _ -> false) calls
  in
  (match dynamic with
   | [] -> ()
   | cs ->
       Fmt.pf ppf "Dynamic CALLs, whose target is only known at run time, so \
                   that they may call it as well:@\n";
       List.iter (pp_call ppf ~what:begin fun c ->
           match c.target with
           | Dynamic id -> Fmt.str "in program %s; name held in %s" c.caller id
           | Static _ -> "in program " ^ c.caller
         end) cs);
  (* Calls of the program *)
  let programs =
    List.sort_uniq compare @@
    List.map (fun (file, (e: LINKS.entry)) ->
        canonical file, normalize_program_name e.entry_program) definitions
  in
  let own_calls =
    List.filter (fun (file, (c: LINKS.call)) ->
        List.mem (canonical file, normalize_program_name c.caller) programs)
      calls
  in
  let defined_in name =
    List.find_map (fun (file, (e: LINKS.entry)) ->
        if normalize_program_name e.entry_name = normalize_program_name name
        then Some (display_path registry (Lsp.Uri.of_path file))
        else None) entries
  in
  (match definitions, own_calls with
   | [], _ -> ()
   | _, [] ->
       Fmt.pf ppf "Program %s calls no other program.@\n"
         (String.concat ", " (List.sort_uniq compare (List.map snd programs)))
   | _, cs ->
       Fmt.pf ppf "Calls that program %s makes:@\n"
         (String.concat ", " (List.sort_uniq compare (List.map snd programs)));
       List.iter (pp_call ppf ~what:begin fun c ->
           match c.target with
           | Static t ->
               (match defined_in t with
                | Some p -> Fmt.str "%s, defined in %s" t p
                | None -> Fmt.str "%s, not among the analyzed programs" t)
           | Dynamic id ->
               Fmt.str "dynamic; name held in %s" id
         end) cs);
  pp_omitted ppf (omitted ());
  pp_coverage ~with_editor:env.with_editor ppf registry;
  Fmt.flush ppf ();
  Buffer.contents buf

let copybook_users_definition ~with_editor =
  {
    name = "superbol_cobol_copybook_users";
    display_name = "COBOL Copybook Users";
    reference_name = "cobolCopybookUsers";
    icon = "$(file-symlink-file)";
    user_description = "Programs that include a COBOL copybook, or the \
                        copybooks that a program includes.";
    model_description = "For a COBOL copybook, list the programs of the \
                         workspace that include it, directly or through \
                         another copybook, with the 1-based line and text of \
                         the COPY directive in each program.  Use it before \
                         changing a copybook, e.g. a record layout, to know \
                         which programs the change affects.  For a program, \
                         list the copybooks it includes, in order, with the \
                         file each COPY directive resolves to, or the ones \
                         that are missing.  Only programs that are open or that \
                         SuperBOL has already analyzed are covered; the output \
                         tells how many of the programs of the workspace that \
                         is.";
    input_schema = single_file_schema ~with_editor [];
  }

let callers_definition ~with_editor:_ =
  {
    name = "superbol_cobol_callers";
    display_name = "COBOL Callers";
    reference_name = "cobolCallers";
    icon = "$(call-incoming)";
    user_description = "Programs that call a COBOL program, and the programs \
                        it calls.";
    model_description = "For a COBOL program (or ENTRY point) name, give where \
                         it is defined, the CALL statements of the workspace \
                         that call it with a literal name, the dynamic CALLs \
                         (on an identifier) that may call it at run time, and \
                         the programs that it calls itself, each with its \
                         1-based line and text.  Use it before changing the \
                         interface of a program (its PROCEDURE DIVISION USING \
                         and LINKAGE SECTION), to know which callers the \
                         change affects.  Only programs that are open or that \
                         SuperBOL has already analyzed are covered; the output \
                         tells how many of the programs of the workspace that \
                         is.";
    input_schema = schema ~required:["program"] [
        "program", "string",
        "Name of the program (its PROGRAM-ID), or of an ENTRY point, as CALL \
         statements give it.";
      ];
  }
