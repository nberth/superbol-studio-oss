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

(** What tools for language models share: their definitions, the
    environment they work with, their inputs and outputs, and the
    documents they work on. *)

open Lsp.Types
open Cobol_lsp
open Cobol_lsp.Types

type tool =
  {
    name: string;
    display_name: string;
    reference_name: string;
    icon: string;
    user_description: string;
    model_description: string;
    input_schema: Yojson.Safe.t;
  }

type result =
  {
    text: string;
    is_error: bool;
  }

(* --- Environment --- *)

(** What tools work with.  [opened] are the documents the tool opened, to be
    closed once it is done. *)
type env =
  {
    mutable registry: Server.t;
    open_files: bool;
    mutable opened: Lsp.Uri.t list;
  }

(* --- Inputs --- *)

type arguments = (string * Yojson.Safe.t) list

(** Raised with a message for the language model, on invalid inputs or when
    the tool cannot give a result. *)
exception Tool_error of string

let fail fmt = Fmt.kstr (fun msg -> raise (Tool_error msg)) fmt

let string_arg name (args: arguments) =
  match List.assoc_opt name args with
  | None | Some `Null -> None
  | Some (`String s) -> Some s
  | Some _ -> fail "`%s` must be a string." name

let int_arg name (args: arguments) =
  match List.assoc_opt name args with
  | None | Some `Null -> None
  | Some (`Int i) -> Some i
  | Some (`Float f) when Float.is_integer f -> Some (int_of_float f)
  | Some _ -> fail "`%s` must be an integer." name

let file_path_arg = "filePath"

(** URI of the file given as argument, which should be absolute, but may be
    relative to the root directory of the only project. *)
let file_uri registry args =
  match string_arg file_path_arg args with
  | None ->
      None
  | Some path when not (Filename.is_relative path) ->
      Some (Lsp.Uri.of_path path)
  | Some path ->
      match Project.SET.elements registry.Server.projects with
      | [project] ->
          let rootdir = Project.(string_of_rootdir @@ rootdir project) in
          Some (Lsp.Uri.of_path (Filename.concat rootdir path))
      | _ ->
          fail "%S is not an absolute path." path

let required_file_uri registry args =
  match file_uri registry args with
  | Some uri -> uri
  | None -> fail "No file was given (`%s`)." file_path_arg

(* --- Outputs --- *)

(** Path of [uri], relative to the root directory of its project if it is in
    one. *)
let display_path registry uri =
  let path = Utils.path_of_uri uri in
  match Project.SET.for_ ~uri registry.Server.projects with
  | project ->
      let rootdir = Project.(string_of_rootdir @@ rootdir project) in
      let prefix = Filename.concat rootdir "" in
      if String.starts_with ~prefix path
      then String.sub path (String.length prefix)
          (String.length path - String.length prefix)
      else path
  | exception Not_found ->
      path

(** 1-based line range, from 0-based line numbers. *)
let pp_lines ppf (first, last) =
  if first = last
  then Fmt.pf ppf "[L%d]" (first + 1)
  else Fmt.pf ppf "[L%d-%d]" (first + 1) (last + 1)

let range_lines (r: Range.t) = r.start.line, r.end_.line

(** Maximum number of lines in outputs, so as to spare the context of language
    models on very large programs or workspaces. *)
let max_output_lines = 2000

let plural n word = if n = 1 then word else word ^ "s"

(* --- Documents --- *)

(** The open document at [uri], analyzed.  Documents are looked up by their
    canonical paths, as the client may spell their URIs differently. *)
let find_doc registry uri =
  let path = Superbol_cache.Witness.canonical_path @@ Utils.path_of_uri uri in
  URIMap.fold begin fun doc_uri doc found ->
    match found with
    | Some _ -> found
    | None ->
        if Superbol_cache.Witness.canonical_path
            (Utils.path_of_uri doc_uri) = path
        then Some doc else None
  end registry.Server.docs None

(** [open_doc env uri] opens the document at [uri] from disk, if [env] allows
    it. *)
let open_doc env uri =
  let path = Utils.path_of_uri uri in
  if not env.open_files then
    fail "%s is not open in the editor." (display_path env.registry uri)
  else if not (Sys.file_exists path) || Sys.is_directory path then
    fail "There is no file %s." path
  else begin
    env.registry <- Server.open_from_disk ~uri env.registry;
    env.opened <- uri :: env.opened;
    find_doc env.registry uri
  end

let checked_doc env uri =
  let registry = env.registry in
  match
    match find_doc registry uri with
    | None -> open_doc env uri
    | found -> found
  with
  | None ->
      fail "Unable to analyze %s." (display_path registry uri)
  | Some doc ->
      match Document.checked doc with
      | checked -> doc, checked
      | exception Document.Copybook _ ->
          fail "%s is a copybook: it is only analyzed as part of the programs \
                that include it." (display_path registry uri)
      | exception Document.Unparseable _ ->
          fail "%s could not be parsed." (display_path registry uri)

(** [source_line env] gives the text of line [n] (0-based) of the file at a
    given URI: its contents as open, or else as on disk. *)
let source_line env =
  let files = Hashtbl.create 3 in
  let lines_of uri project =
    let path = Utils.path_of_uri uri in
    match Hashtbl.find_opt files path with
    | Some lines -> lines
    | None ->
        let text =
          match find_doc env.registry uri with
          | Some doc ->
              Lsp.Text_document.text doc.Document.textdoc
          | None ->
              try Project_cache.read_source_file project path
              with Sys_error _ -> ""
        in
        let lines = Array.of_list (String.split_on_char '\n' text) in
        Hashtbl.add files path lines;
        lines
  in
  fun ~project uri n ->
    let lines = lines_of uri project in
    if n < 0 || n >= Array.length lines then "" else
      let line = String.trim lines.(n) in
      if String.length line <= 160 then line
      else String.sub line 0 157 ^ "..."

(* --- Definitions --- *)

let schema ?(required = []) properties : Yojson.Safe.t =
  `Assoc ([
      "type", `String "object";
      "properties", `Assoc (List.map (fun (name, typ, description) ->
          name, `Assoc ["type", `String typ;
                        "description", `String description]) properties);
    ] @ match required with
    | [] -> []
    | r -> ["required", `List (List.map (fun s -> `String s) r)])

let file_path_property ?default () =
  file_path_arg, "string",
  "Absolute path of the COBOL source file." ^
  match default with
  | None -> ""
  | Some default -> " Defaults to " ^ default ^ "."

(* Tools on a single file default to the one of the active editor, if any. *)
let single_file_schema ~with_editor ?(required = []) properties =
  if with_editor
  then schema ~required (file_path_property () ~default:"the file shown in \
                                                         the active editor"
                         :: properties)
  else schema ~required:(file_path_arg :: required)
      (file_path_property () :: properties)
