(**************************************************************************)
(*                                                                        *)
(*                        SuperBOL OSS Studio                             *)
(*                                                                        *)
(*  Copyright (c) 2026 OCamlPro SAS                                  *)
(*                                                                        *)
(* All rights reserved.                                                   *)
(* This source code is licensed under the GNU Affero General Public       *)
(* License version 3 found in the LICENSE.md file in the root directory   *)
(* of this source tree.                                                   *)
(*                                                                        *)
(**************************************************************************)

(** Tests of the tools for language models. *)

open Lsp_testing

module TOOLS = Cobol_lm_tools

let prog = {cobol|
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAYROLL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-AMOUNT   PIC 9(5)V99.
          05 WS-STATUS   PIC X.
             88 WS-OK    VALUE "Y".
       77 WS-COUNT       PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           PERFORM INIT-PARA
           PERFORM CALC-TAX
           IF WS-OK
              GO TO END-PARA
           END-IF.
       NEXT-PARA.
           ADD 1 TO WS-COUNT.
       END-PARA.
           CALL "SUB" STOP RUN.
       WORK-SECTION SECTION.
       INIT-PARA.
           MOVE 0 TO WS-AMOUNT.
       CALC-TAX.
           COMPUTE WS-AMOUNT = WS-AMOUNT * 2.
|cobol}

let broken = {cobol|
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BROKEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3.
       PROCEDURE DIVISION.
           STOP RUN.
|cobol}

(** Calls the tool [name] with [arguments], and prints its result; gives the
    resulting server. *)
let call ?extensions ?open_files ?with_editor server name arguments =
  let TOOLS.Types.{ text; is_error }, server =
    TOOLS.call ?extensions ?open_files ?with_editor server ~name ~arguments in
  Printf.printf "### %s%s\n%s\n" name (if is_error then " (error)" else "") text;
  server

let file projdir name = "filePath", `String (Filename.concat projdir name)

let%expect_test "tools on open documents" =
  let { end_with_postproc; projdir }, server = make_lsp_project () in
  let server, _ = add_cobol_doc server ~projdir "payroll.cob" prog in
  let server, _ = add_cobol_doc server ~projdir "broken.cob" broken in
  let server = call server "superbol_cobol_outline" [file projdir "payroll.cob"] in
  let server = call server "superbol_cobol_outline"
      [file projdir "payroll.cob"; "maxDepth", `Int 3] in
  let server = call server "superbol_cobol_find_symbol"
      ["query", `String "ws"; "limit", `Int 3] in
  let server = call server "superbol_cobol_diagnostics" [] in
  let server = call server "superbol_cobol_diagnostics"
      [file projdir "payroll.cob"] in
  let server = call server "superbol_cobol_project_settings"
      [file projdir "payroll.cob"] in
  let server = call server "superbol_cobol_control_flow"
      [file projdir "payroll.cob"] in
  let server = call server "superbol_cobol_control_flow"
      [file projdir "payroll.cob"; "name", `String "WORK-SECTION (PAYROLL)"] in
  let server = call server "superbol_cobol_control_flow"
      [file projdir "payroll.cob"; "name", `String "NOPE"] in
  let server = call server "superbol_cobol_outline" [] in
  let server = call server "superbol_cobol_find_symbol" ["query", `Int 3] in
  let _server = call server "nope" [] in
  end_with_postproc [%expect.output];
  [%expect {|
    {"params":{"diagnostics":[],"uri":"file://__rootdir__/payroll.cob"},"method":"textDocument/publishDiagnostics","jsonrpc":"2.0"}
    {"params":{"diagnostics":[{"message":"Missing <picture character string> .","range":{"end":{"character":19,"line":5},"start":{"character":19,"line":5}},"severity":4},{"message":"Invalid syntax","range":{"end":{"character":20,"line":5},"start":{"character":19,"line":5}},"severity":1}],"uri":"file://__rootdir__/broken.cob"},"method":"textDocument/publishDiagnostics","jsonrpc":"2.0"}
    ### superbol_cobol_outline
    Outline of payroll.cob (lines are 1-based; indentation shows nesting):
    PROGRAM-ID. PAYROLL  [L2-27]
      DATA DIVISION  [L4-10]
        WORKING-STORAGE SECTION  [L5-10]
          01 WS-REC  [L6-9]
            05 WS-AMOUNT  [L7]
            05 WS-STATUS  [L8-9]
              88 WS-OK  [L9]
          77 WS-COUNT  [L10]
      PROCEDURE DIVISION  [L11-27]
        MAIN-SECTION SECTION  [L12-22]
          MAIN-PARA  [L13-18]
          NEXT-PARA  [L19-20]
          END-PARA  [L21-22]
        WORK-SECTION SECTION  [L23-27]
          INIT-PARA  [L24-25]
          CALC-TAX  [L26-27]
    ### superbol_cobol_outline
    Outline of payroll.cob (lines are 1-based; indentation shows nesting):
    PROGRAM-ID. PAYROLL  [L2-27]
      DATA DIVISION  [L4-10]
        WORKING-STORAGE SECTION  [L5-10]  (5 nested symbols hidden)
      PROCEDURE DIVISION  [L11-27]
        MAIN-SECTION SECTION  [L12-22]  (3 nested symbols hidden)
        WORK-SECTION SECTION  [L23-27]  (2 nested symbols hidden)
    ### superbol_cobol_find_symbol
    Symbols matching "ws", best matches first (lines are 1-based):
    data item WS-AMOUNT (in PAYROLL): payroll.cob [L7]
    data item WS-COUNT (in PAYROLL): payroll.cob [L10]
    condition-name WS-OK (in PAYROLL): payroll.cob [L9]
    ... more matches omitted; refine the query, or raise `limit`.
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them).
    ### superbol_cobol_diagnostics
    SuperBOL reports 1 error and 0 warnings in the workspace (lines and columns are 1-based):
    broken.cob:6:20: error: Invalid syntax
    broken.cob:6:20: hint: Missing <picture character string> .
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them).
    ### superbol_cobol_diagnostics
    SuperBOL reports no problems in payroll.cob.
    {"params":{"message":"Getting configuration for project of file://__rootdir__/payroll.cob","type":3},"method":"window/logMessage","jsonrpc":"2.0"}
    ### superbol_cobol_project_settings
    SuperBOL settings of the project that holds payroll.cob:
    cobol.dialect: "default"
    cobol.sourceFormat: "auto"
    cobol.sourceFormatByExtension: {}
    cobol.copybooks: [{"dir":"."}]
    cobol.copyexts: ["cpy","cbl","cob"]
    cobol.excludeDirs: ["_build","_opam","node_modules"]
    cobol.mfComment: false
    ### superbol_cobol_control_flow
    Control flow graph of PAYROLL in payroll.cob.  For each node (paragraph, section, or entry point): the nodes it performs (PERFORM), goes to (GO TO), and falls through to (continuing with the next node in sequence); lines are 1-based.
    Entry point: falls through to MAIN-PARA IN MAIN-SECTION
    CALL "SUB": no successor (returns to its performer, or ends the run)
    MAIN-PARA IN MAIN-SECTION [L13]: performs INIT-PARA IN WORK-SECTION, CALC-TAX IN WORK-SECTION; goes to END-PARA IN MAIN-SECTION; falls through to NEXT-PARA IN MAIN-SECTION
    NEXT-PARA IN MAIN-SECTION [L19]: falls through to END-PARA IN MAIN-SECTION
    END-PARA IN MAIN-SECTION [L21]: performs CALL "SUB"
    INIT-PARA IN WORK-SECTION [L24]: falls through to CALC-TAX IN WORK-SECTION
    CALC-TAX IN WORK-SECTION [L26]: no successor (returns to its performer, or ends the run)
    Other graphs available in the same file (with `name`):
    - MAIN-SECTION (PAYROLL)
    - WORK-SECTION (PAYROLL)
    ### superbol_cobol_control_flow
    Control flow graph of WORK-SECTION (PAYROLL) in payroll.cob.  For each node (paragraph, section, or entry point): the nodes it performs (PERFORM), goes to (GO TO), and falls through to (continuing with the next node in sequence); lines are 1-based.
    WORK-SECTION: falls through to INIT-PARA
    INIT-PARA [L24]: falls through to CALC-TAX
    CALC-TAX [L26]: no successor (returns to its performer, or ends the run)
    Other graphs available in the same file (with `name`):
    - PAYROLL
    - MAIN-SECTION (PAYROLL)
    ### superbol_cobol_control_flow (error)
    No control flow graph named "NOPE" in payroll.cob; available graphs are:
    - PAYROLL
    - MAIN-SECTION (PAYROLL)
    - WORK-SECTION (PAYROLL)
    ### superbol_cobol_outline (error)
    No file was given (`filePath`).
    ### superbol_cobol_find_symbol (error)
    `query` must be a string.
    ### nope (error)
    Unknown tool: nope |}]

let%expect_test "tools on documents that are not open" =
  let { end_with_postproc; projdir }, server = make_lsp_project () in
  let server, _ = add_cobol_doc server ~projdir "payroll.cob" prog in
  let server =
    LSP.Server.did_close { textDocument = { uri = Lsp.Uri.of_path @@
                                            Filename.concat projdir
                                              "payroll.cob" } } server in
  let server = call server "superbol_cobol_outline"
      [file projdir "payroll.cob"; "maxDepth", `Int 2] in
  let server = call ~open_files:true server "superbol_cobol_outline"
      [file projdir "payroll.cob"; "maxDepth", `Int 2] in
  (* The document was closed again. *)
  let server = call server "superbol_cobol_control_flow"
      [file projdir "payroll.cob"] in
  let _server = call ~open_files:true server "superbol_cobol_outline"
      [file projdir "missing.cob"] in
  end_with_postproc [%expect.output];
  [%expect {|
    {"params":{"diagnostics":[],"uri":"file://__rootdir__/payroll.cob"},"method":"textDocument/publishDiagnostics","jsonrpc":"2.0"}
    ### superbol_cobol_outline (error)
    payroll.cob is not open in the editor.
    {"params":{"diagnostics":[],"uri":"file://__rootdir__/payroll.cob"},"method":"textDocument/publishDiagnostics","jsonrpc":"2.0"}
    ### superbol_cobol_outline
    Outline of payroll.cob (lines are 1-based; indentation shows nesting):
    PROGRAM-ID. PAYROLL  [L2-27]
      DATA DIVISION  [L4-10]  (6 nested symbols hidden)
      PROCEDURE DIVISION  [L11-27]  (7 nested symbols hidden)
    ### superbol_cobol_control_flow (error)
    payroll.cob is not open in the editor.
    ### superbol_cobol_outline (error)
    There is no file __rootdir__/missing.cob. |}]

let%expect_test "coverage of the workspace" =
  (* With a cache, unlike [make_lsp_project]. *)
  let projdir = Superbol_testutils.Tempdir.make_n_enter "superbol-tools" in
  let write = Lsp_caching.write ~projdir in
  ignore (write Lsp_caching.layout.project_config_filename "");
  ignore (write "payroll.cob" prog);
  ignore (write "broken.cob" broken);
  ignore (write "rec.cpy" "       01 REC PIC X.\n");
  (* Only one of the programs is open, and none has been analyzed before. *)
  let server = Lsp_caching.(open_doc (server ()) ~projdir "payroll.cob") in
  let call ?open_files ?with_editor server name arguments =
    ignore [%expect.output];
    call ?open_files ?with_editor server name arguments
  in
  let server = call server "superbol_cobol_find_symbol"
      ["query", `String "payroll"] in
  [%expect {|
    ### superbol_cobol_find_symbol
    Symbols matching "payroll", best matches first (lines are 1-based):
    program PAYROLL: payroll.cob [L2-27]
    Covers only 1 of the 2 COBOL programs of the workspace (copybooks are covered through the programs that include them): the others have not been analyzed yet, so results may be incomplete.  The user can analyze them with the VS Code command `SuperBOL: Analyze Every COBOL File in the Workspace`. |}];
  let server = call ~with_editor:false server "superbol_cobol_find_symbol"
      ["query", `String "nope"] in
  [%expect {|
    ### superbol_cobol_find_symbol
    No symbol matches "nope".
    Covers only 1 of the 2 COBOL programs of the workspace (copybooks are covered through the programs that include them): the others have not been analyzed yet, so results may be incomplete.  Running `superbol-free cache analyze --project-root . --walk-project` from the root directory of the workspace analyzes them (it may take a while on a large workspace); give it the same `--client-settings`, `--encoding` and `--storage-directory` options as this MCP server, if any. |}];
  let server = call ~with_editor:false server "superbol_cobol_diagnostics" [] in
  [%expect {|
    ### superbol_cobol_diagnostics
    SuperBOL reports no problems in the workspace.
    Covers only 1 of the 2 COBOL programs of the workspace (copybooks are covered through the programs that include them): the others have not been analyzed yet, so results may be incomplete.  Running `superbol-free cache analyze --project-root . --walk-project` from the root directory of the workspace analyzes them (it may take a while on a large workspace); give it the same `--client-settings`, `--encoding` and `--storage-directory` options as this MCP server, if any. |}];
  (* No coverage for a single file. *)
  let server = call server "superbol_cobol_diagnostics"
      [file projdir "payroll.cob"] in
  [%expect {|
    ### superbol_cobol_diagnostics
    SuperBOL reports no problems in payroll.cob. |}];
  (* A tool that opens the other program analyzes it, which completes the
     coverage once it is closed again. *)
  let server = call ~open_files:true server "superbol_cobol_outline"
      [file projdir "broken.cob"; "maxDepth", `Int 1] in
  let _server = call server "superbol_cobol_find_symbol"
      ["query", `String "broken"] in
  [%expect {|
    ### superbol_cobol_find_symbol
    Symbols matching "broken", best matches first (lines are 1-based):
    program BROKEN: broken.cob [L2-8]
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}]

let refs_prog = {cobol|
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 TOTAL       PIC 9(5).
       01 OUT-REC.
          05 TOTAL       PIC 9(5).
       COPY "COUNTERS".
       PROCEDURE DIVISION.
       MAIN-PARA.
      * TOTAL and WS-COUNT in a comment.
           MOVE 1 TO TOTAL IN IN-REC
           MOVE TOTAL OF IN-REC TO TOTAL IN OUT-REC
           PERFORM BUMP-PARA
           DISPLAY WS-COUNT
           STOP RUN.
       BUMP-PARA.
           COPY "BUMP".
|cobol}

let%expect_test "references" =
  let { end_with_postproc; projdir }, server = make_lsp_project () in
  let write name text =
    Out_channel.with_open_bin (Filename.concat projdir name)
      (fun oc -> output_string oc text) in
  write "COUNTERS.cpy" "       01 WS-COUNT        PIC 9(3).\n";
  write "BUMP.cpy" "           ADD 1 TO WS-COUNT.\n";
  let server, _ = add_cobol_doc server ~projdir "refs.cob" refs_prog in
  let refs ?program server name =
    ignore [%expect.output];
    call server "superbol_cobol_references" @@
    [file projdir "refs.cob"; "name", `String name] @
    Option.(to_list @@ map (fun p -> "program", `String p) program)
  in
  let server = refs server "TOTAL IN OUT-REC" in
  [%expect {|
    ### superbol_cobol_references
    Data item TOTAL IN OUT-REC, in program REFS (lines are 1-based).
    Definition:
    refs.cob:9: 05 TOTAL       PIC 9(5).
    Description:
    - In WORKING-STORAGE SECTION
    - PIC 9(5) USAGE DISPLAY
    - 5 bytes at position 1 in `OUT-REC`
    Used on 1 line:
    refs.cob:15: MOVE TOTAL OF IN-REC TO TOTAL IN OUT-REC |}];
  let server = refs server "total of in-rec" ~program:"refs" in
  [%expect {|
    ### superbol_cobol_references
    Data item TOTAL IN IN-REC, in program REFS (lines are 1-based).
    Definition:
    refs.cob:7: 05 TOTAL       PIC 9(5).
    Description:
    - In WORKING-STORAGE SECTION
    - PIC 9(5) USAGE DISPLAY
    - 5 bytes at position 1 in `IN-REC`
    Used on 2 lines:
    refs.cob:14: MOVE 1 TO TOTAL IN IN-REC
    refs.cob:15: MOVE TOTAL OF IN-REC TO TOTAL IN OUT-REC |}];
  let server = refs server "IN-REC" in
  [%expect {|
    ### superbol_cobol_references
    Data item IN-REC, in program REFS (lines are 1-based).
    Definition:
    refs.cob:6: 01 IN-REC.
    Description:
    - In WORKING-STORAGE SECTION
    - Group of 1 subfield
    - 5 bytes
    Used on 2 lines:
    refs.cob:14: MOVE 1 TO TOTAL IN IN-REC
    refs.cob:15: MOVE TOTAL OF IN-REC TO TOTAL IN OUT-REC
    Uses of its subordinate items are not included: look them up by name (see `cobolOutline` for their names). |}];
  let server = refs server "WS-COUNT" in
  [%expect {|
    ### superbol_cobol_references
    Data item WS-COUNT, in program REFS (lines are 1-based).
    Definition:
    COUNTERS.cpy:1: 01 WS-COUNT        PIC 9(3).
    Description:
    - In WORKING-STORAGE SECTION
    - PIC 999 USAGE DISPLAY
    - 3 bytes
    Used on 2 lines:
    refs.cob:17: DISPLAY WS-COUNT
    Of which in copybooks, that other programs may include as well, so that changing these lines may affect them:
    BUMP.cpy:1: ADD 1 TO WS-COUNT.

    It is defined in copybook COUNTERS.cpy, that no other analyzed program includes.
    Covers all 1 COBOL program of the workspace (copybooks are covered through the programs that include them). |}];
  let server = refs server "BUMP-PARA" in
  [%expect {|
    ### superbol_cobol_references
    Paragraph BUMP-PARA, in program REFS (lines are 1-based).
    Definition:
    refs.cob:19: BUMP-PARA.
    Used on 1 line:
    refs.cob:16: PERFORM BUMP-PARA |}];
  let server = refs server "TOTAL" in
  [%expect {|
    ### superbol_cobol_references (error)
    "TOTAL" is ambiguous in program REFS; qualify it as one of:
    - TOTAL IN OUT-REC
    - TOTAL IN IN-REC |}];
  let server = refs server "NOPE" in
  [%expect {|
    ### superbol_cobol_references (error)
    No data item, paragraph or section named "NOPE" in refs.cob.  Use `cobolOutline` or `cobolSymbol` to find the right name. |}];
  let server = refs server "TOTAL IN" in
  [%expect {|
    ### superbol_cobol_references (error)
    Invalid name "TOTAL IN": expected a name, possibly qualified, as in `WS-AMOUNT IN WS-REC`. |}];
  let server = refs server "TOTAL" ~program:"OTHER" in
  [%expect {|
    ### superbol_cobol_references (error)
    No program "OTHER" in refs.cob; its programs are: REFS. |}];
  let _server = call server "superbol_cobol_references"
      [file projdir "refs.cob"] in
  end_with_postproc [%expect.output];
  [%expect {|
    ### superbol_cobol_references (error)
    No name was given. |}]

let descr_prog = {cobol|
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-CODE      PIC X(4).
          05 WS-NUM REDEFINES WS-CODE PIC 9(4).
          05 WS-AMOUNT    PIC S9(7)V99 COMP-3.
          05 WS-TAB       OCCURS 10 TIMES INDEXED BY WS-IDX.
             10 WS-ITEM   PIC X(2).
          05 WS-STATUS    PIC X.
             88 WS-OK     VALUE "Y".
       LINKAGE SECTION.
       01 LK-PARAM        PIC 9(4) COMP.
       PROCEDURE DIVISION USING LK-PARAM.
           MOVE WS-ITEM (1) TO WS-CODE
           SET WS-IDX TO 1
           IF WS-OK ADD 1 TO WS-AMOUNT END-IF
           MOVE WS-NUM TO LK-PARAM
           GOBACK.
|cobol}

let%expect_test "descriptions of data items" =
  let { end_with_postproc; projdir }, server = make_lsp_project () in
  let server, _ = add_cobol_doc server ~projdir "descr.cob" descr_prog in
  let server =
    List.fold_left begin fun server name ->
      call server "superbol_cobol_references"
        [file projdir "descr.cob"; "name", `String name]
    end server ["WS-NUM"; "WS-AMOUNT"; "WS-ITEM"; "WS-IDX"; "WS-OK";
                "LK-PARAM"; "WS-REC"]
  in
  ignore server;
  end_with_postproc [%expect.output];
  [%expect {|
    {"params":{"diagnostics":[],"uri":"file://__rootdir__/descr.cob"},"method":"textDocument/publishDiagnostics","jsonrpc":"2.0"}
    ### superbol_cobol_references
    Data item WS-NUM IN WS-REC, in program DESCR (lines are 1-based).
    Definition:
    descr.cob:8: 05 WS-NUM REDEFINES WS-CODE PIC 9(4).
    Description:
    - In WORKING-STORAGE SECTION
    - PIC 9(4) USAGE DISPLAY
    - Redefines `WS-CODE IN WS-REC`
    - 4 bytes at position 1 in `WS-REC`
    Used on 1 line:
    descr.cob:20: MOVE WS-NUM TO LK-PARAM
    ### superbol_cobol_references
    Data item WS-AMOUNT IN WS-REC, in program DESCR (lines are 1-based).
    Definition:
    descr.cob:9: 05 WS-AMOUNT    PIC S9(7)V99 COMP-3.
    Description:
    - In WORKING-STORAGE SECTION
    - PIC S9(7)V99 USAGE PACKED-DECIMAL
    - 5 bytes at position 5 in `WS-REC`
    Used on 1 line:
    descr.cob:19: IF WS-OK ADD 1 TO WS-AMOUNT END-IF
    ### superbol_cobol_references
    Data item WS-ITEM IN WS-TAB IN WS-REC, in program DESCR (lines are 1-based).
    Definition:
    descr.cob:11: 10 WS-ITEM   PIC X(2).
    Description:
    - In WORKING-STORAGE SECTION
    - OCCURS 10 TIMES
    - PIC XX USAGE DISPLAY
    - 2 bytes per occurrence, in table of 10×2 (=20) bytes at position 10 in `WS-REC`
    Used on 1 line:
    descr.cob:17: MOVE WS-ITEM (1) TO WS-CODE
    ### superbol_cobol_references
    Table index WS-IDX IN WS-TAB IN WS-REC, in program DESCR (lines are 1-based).
    Definition:
    descr.cob:10: 05 WS-TAB       OCCURS 10 TIMES INDEXED BY WS-IDX.
    Description:
    - In WORKING-STORAGE SECTION
    - Index of table `WS-TAB IN WS-REC`
    - 10×2 (=20) bytes at position 10 in `WS-REC`
    Used on 1 line:
    descr.cob:18: SET WS-IDX TO 1
    ### superbol_cobol_references
    Condition-name (level 88) WS-OK IN WS-STATUS IN WS-REC, in program DESCR (lines are 1-based).
    Definition:
    descr.cob:13: 88 WS-OK     VALUE "Y".
    Description:
    - In WORKING-STORAGE SECTION
    - Condition on `WS-STATUS IN WS-REC`
    - PIC X USAGE DISPLAY
    - 1 byte at position 30 in `WS-REC`
    Used on 1 line:
    descr.cob:19: IF WS-OK ADD 1 TO WS-AMOUNT END-IF
    ### superbol_cobol_references
    Data item LK-PARAM, in program DESCR (lines are 1-based).
    Definition:
    descr.cob:15: 01 LK-PARAM        PIC 9(4) COMP.
    Description:
    - In LINKAGE SECTION (shared with the caller of the program)
    - PIC 9(4) USAGE BINARY
    - 2 bytes
    Used on 2 lines:
    descr.cob:16: PROCEDURE DIVISION USING LK-PARAM.
    descr.cob:20: MOVE WS-NUM TO LK-PARAM
    ### superbol_cobol_references
    Data item WS-REC, in program DESCR (lines are 1-based).
    Definition:
    descr.cob:6: 01 WS-REC.
    Description:
    - In WORKING-STORAGE SECTION
    - Group of 4 subfields
    - 30 bytes
    No uses.
    Uses of its subordinate items are not included: look them up by name (see `cobolOutline` for their names). |}]

let main_prog = {cobol|
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "REC".
       01 WS-PROG        PIC X(8) VALUE "SUB".
       PROCEDURE DIVISION.
           CALL "SUB" USING CUST-REC
           CALL WS-PROG USING CUST-REC
           CALL "SUB-ALT"
           STOP RUN.
|cobol}

let sub_prog = {cobol|
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       COPY "OUTER".
       PROCEDURE DIVISION USING CUST-REC.
           CALL "MISSINGPROG"
           GOBACK.
       ALT-ENTRY.
           ENTRY "SUB-ALT".
           COPY "NOPE".
           GOBACK.
|cobol}

let%expect_test "links between files" =
  let projdir = Superbol_testutils.Tempdir.make_n_enter "superbol-tools" in
  let write = Lsp_caching.write ~projdir in
  ignore (write Lsp_caching.layout.project_config_filename "");
  ignore (write "REC.cpy" "       01 CUST-REC.\n          05 CUST-ID PIC 9(4).\n");
  ignore (write "OUTER.cpy" "      * Includes REC.\n       COPY \"REC\".\n");
  let main = write "main.cob" main_prog in
  let sub = write "sub.cob" sub_prog in
  (* Analyzed by `superbol cache analyze', and not open. *)
  let setup = Superbol_free_lib.Project_commands.lsp_like_setup () in
  let common = fst (Superbol_free_lib.Common_args.get ()) () in
  List.iter (fun f ->
      ignore (Superbol_free_lib.Project_commands.analyze_file_for_lsp ~setup
                common f)) [main; sub];
  let server =
    Lsp_caching.server ~workspace_folders:[Lsp.Uri.of_path projdir] () in
  (* Only tool outputs are shown, without the messages of the server (whose
     cache is verbose here). *)
  let call ?open_files server name arguments =
    ignore [%expect.output];
    let server = call ?open_files server name arguments in
    let output = [%expect.output] in
    let tool_output =
      let start = Str.search_forward (Str.regexp_string "### ") output 0 in
      String.sub output start (String.length output - start)
    in
    print_string tool_output;
    server
  in
  let server = call server "superbol_cobol_copybook_users"
      [file projdir "REC.cpy"] in
  [%expect {|
    ### superbol_cobol_copybook_users
    Copybook REC.cpy is included by 2 programs (lines are 1-based; each line is the COPY in the program that brings it in):
    main.cob:6: COPY "REC".
    sub.cob:6: COPY "OUTER".  (through OUTER.cpy:2, which includes it)
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  let server = call server "superbol_cobol_copybook_users"
      [file projdir "OUTER.cpy"] in
  [%expect {|
    ### superbol_cobol_copybook_users
    Copybook OUTER.cpy is included by 1 program (lines are 1-based; each line is the COPY in the program that brings it in):
    sub.cob:6: COPY "OUTER".
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  let server = call server "superbol_cobol_copybook_users"
      [file projdir "sub.cob"] in
  [%expect {|
    ### superbol_cobol_copybook_users
    Copybooks that sub.cob includes, in order (lines are 1-based):
    sub.cob:6: COPY "OUTER".  -> OUTER.cpy
    OUTER.cpy:2: COPY "REC".  -> REC.cpy
    sub.cob:12: COPY "NOPE".  -> NOPE: not found in the copybook paths of the project (see `cobolSettings`) |}];
  let server = call server "superbol_cobol_callers"
      ["program", `String "sub"] in
  [%expect {|
    ### superbol_cobol_callers
    Program SUB is defined in sub.cob:3.
    Called with a literal name by (lines are 1-based):
    main.cob:9: CALL "SUB" USING CUST-REC  (in program MAINPROG)
    Dynamic CALLs, whose target is only known at run time, so that they may call it as well:
    main.cob:10: CALL WS-PROG USING CUST-REC  (in program MAINPROG; name held in WS-PROG)
    Calls that program SUB makes:
    sub.cob:8: CALL "MISSINGPROG"  (MISSINGPROG, not among the analyzed programs)
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  let server = call server "superbol_cobol_callers"
      ["program", `String "SUB-ALT"] in
  [%expect {|
    ### superbol_cobol_callers
    SUB-ALT is an entry point (ENTRY) of program SUB, in sub.cob:11.
    Called with a literal name by (lines are 1-based):
    main.cob:11: CALL "SUB-ALT"  (in program MAINPROG)
    Dynamic CALLs, whose target is only known at run time, so that they may call it as well:
    main.cob:10: CALL WS-PROG USING CUST-REC  (in program MAINPROG; name held in WS-PROG)
    Calls that program SUB makes:
    sub.cob:8: CALL "MISSINGPROG"  (MISSINGPROG, not among the analyzed programs)
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  let server = call server "superbol_cobol_callers"
      ["program", `String "MAINPROG"] in
  [%expect {|
    ### superbol_cobol_callers
    Program MAINPROG is defined in main.cob:3.
    No analyzed program calls MAINPROG with a literal name.
    Dynamic CALLs, whose target is only known at run time, so that they may call it as well:
    main.cob:10: CALL WS-PROG USING CUST-REC  (in program MAINPROG; name held in WS-PROG)
    Calls that program MAINPROG makes:
    main.cob:9: CALL "SUB" USING CUST-REC  (SUB, defined in sub.cob)
    main.cob:10: CALL WS-PROG USING CUST-REC  (dynamic; name held in WS-PROG)
    main.cob:11: CALL "SUB-ALT"  (SUB-ALT, defined in sub.cob)
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  let server = call server "superbol_cobol_callers"
      ["program", `String "MISSINGPROG"] in
  [%expect {|
    ### superbol_cobol_callers
    No analyzed program or entry point is named MISSINGPROG.
    Called with a literal name by (lines are 1-based):
    sub.cob:8: CALL "MISSINGPROG"  (in program SUB)
    Dynamic CALLs, whose target is only known at run time, so that they may call it as well:
    main.cob:10: CALL WS-PROG USING CUST-REC  (in program MAINPROG; name held in WS-PROG)
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  (* Items defined in a copybook, used in the programs that include it. *)
  let server = Lsp_caching.open_doc server ~projdir "main.cob" in
  let server = call server "superbol_cobol_references"
      [file projdir "main.cob"; "name", `String "CUST-REC"] in
  [%expect {|
    ### superbol_cobol_references
    Data item CUST-REC, in program MAINPROG (lines are 1-based).
    Definition:
    REC.cpy:1: 01 CUST-REC.
    Description:
    - In WORKING-STORAGE SECTION
    - Group of 1 subfield
    - 4 bytes
    Used on 2 lines:
    main.cob:9: CALL "SUB" USING CUST-REC
    main.cob:10: CALL WS-PROG USING CUST-REC
    Uses of its subordinate items are not included: look them up by name (see `cobolOutline` for their names).

    It is defined in copybook REC.cpy, that 1 other analyzed program includes.

    In program SUB (sub.cob), as CUST-REC:
    Used on 1 line:
    sub.cob:7: PROCEDURE DIVISION USING CUST-REC.
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  let server = call server "superbol_cobol_references"
      [file projdir "main.cob"; "name", `String "CUST-ID";
       "maxPrograms", `Int 0] in
  [%expect {|
    ### superbol_cobol_references
    Data item CUST-ID IN CUST-REC, in program MAINPROG (lines are 1-based).
    Definition:
    REC.cpy:2: 05 CUST-ID PIC 9(4).
    Description:
    - In WORKING-STORAGE SECTION
    - PIC 9(4) USAGE DISPLAY
    - 4 bytes at position 1 in `CUST-REC`
    No uses.

    It is defined in copybook REC.cpy, that 1 other analyzed program includes.

    Not looked at, beyond `maxPrograms` (0): sub.cob.
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}];
  (* Where called programs are defined. *)
  let server = call server "superbol_cobol_control_flow"
      [file projdir "main.cob"] in
  [%expect {|
    ### superbol_cobol_control_flow
    Control flow graph of MAINPROG in main.cob.  For each node (paragraph, section, or entry point): the nodes it performs (PERFORM), goes to (GO TO), and falls through to (continuing with the next node in sequence); lines are 1-based.
    CALL WS-PROG: no successor (returns to its performer, or ends the run)
    CALL "SUB" (defined in sub.cob): no successor (returns to its performer, or ends the run)
    CALL "SUB-ALT" (defined in sub.cob): no successor (returns to its performer, or ends the run)
    Entry paragraph [L9-12]: performs CALL WS-PROG, CALL "SUB" (defined in sub.cob), CALL "SUB-ALT" (defined in sub.cob) |}];
  (* A copybook that no program includes. *)
  ignore (write "UNUSED.cpy" "       01 U PIC X.\n");
  let server = Lsp_caching.open_doc server ~projdir "UNUSED.cpy" in
  let _server = call server "superbol_cobol_copybook_users"
      [file projdir "UNUSED.cpy"] in
  [%expect {|
    ### superbol_cobol_copybook_users
    No analyzed COBOL program includes copybook UNUSED.cpy.
    Covers all 2 COBOL programs of the workspace (copybooks are covered through the programs that include them). |}]

let%expect_test "definitions without editor" =
  List.iter begin fun TOOLS.Types.{ name; input_schema; _ } ->
    Printf.printf "%s: %s\n" name
      (Yojson.Safe.to_string @@ Yojson.Safe.Util.member "required" input_schema)
  end (TOOLS.definitions ~with_editor:false ());
  [%expect {|
    superbol_cobol_outline: ["filePath"]
    superbol_cobol_find_symbol: ["query"]
    superbol_cobol_diagnostics: null
    superbol_cobol_project_settings: null
    superbol_cobol_references: ["filePath","name"]
    superbol_cobol_copybook_users: ["filePath"]
    superbol_cobol_callers: ["program"]
    superbol_cobol_control_flow: ["filePath"] |}]

(* A tool given by an extension, that greets whom it is told to. *)
let greet : TOOLS.Types.implementation =
  {
    definition = begin fun ~with_editor ->
      {
        name = "test_greet";
        display_name = "Greet";
        reference_name = "greet";
        icon = "$(smiley)";
        user_description = "Greets someone.";
        model_description =
          if with_editor then "Greets someone, in the editor."
          else "Greets someone.";
        input_schema =
          TOOLS.Tool.schema ~required:["who"]
            ["who", "string", "Whom to greet."];
      }
    end;
    run = begin fun _env arguments ->
      match TOOLS.Tool.string_arg "who" arguments with
      | Some who -> "Hello, " ^ who ^ "!"
      | None -> TOOLS.Tool.fail "Whom should I greet?"
    end;
  }

let%expect_test "tools of extensions" =
  let extensions = TOOLS.Types.{ additional_tools = [greet] } in
  List.iter begin fun TOOLS.Types.{ name; model_description; _ } ->
    if name = "test_greet" then print_endline model_description
  end (TOOLS.definitions ~extensions ~with_editor:false ());
  Printf.printf "%d tools, %d without extensions\n"
    (List.length @@ TOOLS.definitions ~extensions ~with_editor:true ())
    (List.length @@ TOOLS.definitions ~with_editor:true ());
  let { end_with_postproc; _ }, server = make_lsp_project () in
  let server = call ~extensions server "test_greet" ["who", `String "COBOL"] in
  let server = call ~extensions server "test_greet" [] in
  let _server = call server "test_greet" ["who", `String "COBOL"] in
  end_with_postproc [%expect.output];
  [%expect {|
    Greets someone.
    9 tools, 8 without extensions
    ### test_greet
    Hello, COBOL!
    ### test_greet (error)
    Whom should I greet?
    ### test_greet (error)
    Unknown tool: test_greet |}]
