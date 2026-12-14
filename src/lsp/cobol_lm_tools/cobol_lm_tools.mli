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

(** Tools for language models (e.g. AI agents), built on what the language
    server knows of the workspace.  Clients expose them, e.g. as language model
    tools in VS Code, or through an MCP server; their outputs are text meant for
    language models.

    Extension libraries may give more tools (see {!Types.extensions}). *)

(** Types of tools: their definitions, environment, inputs, outputs, and
    implementations. *)
module Types = Lm_tools_types

(** What tools share: helpers to read their inputs, format their outputs,
    and find the documents they work on.  Exported for extension libraries to
    define their own tools. *)
module Tool = Tool

open Types

(** {2 Extensions} *)

(** No additional tools. *)
val default_extensions: extensions

(** {2 Tools} *)

(** Every tool, built-in or from [extensions].  Unless [with_editor] holds,
    descriptions do not refer to an editor, and tools that work on a single
    file require one. *)
val definitions
  : ?extensions: extensions
  -> with_editor: bool
  -> unit
  -> tool list

(** [call ?extensions ?open_files registry ~name ~arguments] runs the tool
    [name], built-in or from [extensions], with the given arguments (as
    described by its input schema).  Tools that work on a given file (outline
    and control flow) need that file to be open: unless [open_files] holds (it
    does not by default), they fail otherwise; if it holds, they open it from
    disk (see {!Cobol_lsp.Server.open_from_disk}), and close it once done.
    [with_editor] (defaults to [true]) tells whether tools run for an editor, as
    in {!definitions}: it bears on the advice outputs give, e.g. on how to
    analyze files that are not yet analyzed.  Also gives the resulting server,
    that may have loaded some projects. *)
val call
  : ?extensions: extensions
  -> ?open_files: bool
  -> ?with_editor: bool
  -> Cobol_lsp.Server.t
  -> name: string
  -> arguments: (string * Yojson.Safe.t) list
  -> result * Cobol_lsp.Server.t

(** {2 Requests of language servers} *)

(** [request_handler ?extensions ()] handles [superbol/callTool] requests,
    that language servers get from clients that expose the tools, e.g. the VS
    Code extension.  Params: [{ "name": tool, "arguments": { ... } }]; reply:
    [{ "text": text, "isError": bool }], as {!call} with [extensions] and
    default options gives them. *)
val request_handler
  : ?extensions: extensions
  -> unit
  -> Cobol_lsp.Request.TYPES.alternate_handler

(** [extend ?extensions lsp_extensions] adds [request_handler ?extensions ()]
    to the handlers of [lsp_extensions], after those it already has. *)
val extend
  : ?extensions: extensions
  -> Cobol_lsp.extensions
  -> Cobol_lsp.extensions
