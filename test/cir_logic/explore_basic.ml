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

let%expect_test "conditional" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       procedure division.
           display "start"
           if I = 1 then
             display "then"
             if I = 2 then
               display "nested"
               stop run
             end-if
           else
             display "else"
           end-if
           display "end".
  |};
  [%expect {|
    "start", "then", "nested" (status 0)
    "start", "then", "end" (status 0)
    "start", "else", "end" (status 0) |}]

let%expect_test "goto-depending" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       procedure division.
           go to a b depending on I
           display "fell through".
       a.
           display "a"
           stop run.
       b.
           display "b".
  |};
  [%expect {|
    "fell through", "a" (status 0)
    "a" (status 0)
    "b" (status 0) |}]

let%expect_test "perform-times" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 N             PIC 9.
       procedure division.
           perform 2 times
             display "fixed"
           end-perform
           perform p N times.
           stop run.
       p.
           display "p".
  |};
  [%expect {|
    "fixed", "fixed" (status 0)
    "fixed", "fixed", "p" (status 0)
    "fixed", "fixed", "p", "p" (status 0) |}]

let%expect_test "size-error" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       procedure division.
           add 1 to I
             on size error display "size error"
             not on size error display "ok"
           end-add.
  |};
  [%expect {|
    "size error" (status 0)
    "ok" (status 0) |}]

let%expect_test "size-error-several-targets" =
  (* One flag for the whole statement: two paths, not one per target. *)
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 9.
       77 B             PIC 9.
       77 C             PIC 9.
       procedure division.
           add 1 to A, B, C
             on size error display "size error"
             not on size error display "ok".
  |};
  [%expect {|
    "size error" (status 0)
    "ok" (status 0) |}]

let%expect_test "divide-several-targets-checks" =
  (* Each target may end the program on a zero divisor, checked before the
     division, or on a size error, checked after it. *)
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 9.
       77 B             PIC 9.
       77 D             PIC 9.
       procedure division.
           divide D into A, B
           display "end".
  |} ~fatal_exceptions:begin function
    | Size _ -> true
    | e -> Cir_builder.Types.default_fatal_exceptions e
  end;
  [%expect{|
    prog.cob:9.11-9.29:
       6          77 B             PIC 9.
       7          77 D             PIC 9.
       8          procedure division.
       9 >            divide D into A, B
    ----              ^^^^^^^^^^^^^^^^^^
      10              display "end".
      11
    Error: Size error: division by zero

    prog.cob:9.11-9.29:
       6          77 B             PIC 9.
       7          77 D             PIC 9.
       8          procedure division.
       9 >            divide D into A, B
    ----              ^^^^^^^^^^^^^^^^^^
      10              display "end".
      11
    Error: Size error

    prog.cob:9.11-9.29:
       6          77 B             PIC 9.
       7          77 D             PIC 9.
       8          procedure division.
       9 >            divide D into A, B
    ----              ^^^^^^^^^^^^^^^^^^
      10              display "end".
      11
    Error: Size error: division by zero

    prog.cob:9.11-9.29:
       6          77 B             PIC 9.
       7          77 D             PIC 9.
       8          procedure division.
       9 >            divide D into A, B
    ----              ^^^^^^^^^^^^^^^^^^
      10              display "end".
      11
    Error: Size error

    "end" (status 0) |}]

let%expect_test "divide-remainder-iso" =
  (* The remainder is computed unless the quotient raised.  The flag is tested
     twice, and this VM's conditions are abstract, so it also explores the
     infeasible path where the quotient raised and the handler is "ok". *)
  Explore_testing.explore ~iso_remainder:true {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 99.
       77 D             PIC 9.
       77 Q             PIC 9.
       77 R             PIC 9.
       procedure division.
           divide D into A giving Q remainder R
             on size error display "error"
             not on size error display "ok".
  |};
  [%expect{|
    "error" (status 0)
    "ok" (status 0)
    "error" (status 0)
    "ok" (status 0) |}]

let%expect_test "unbounded-loop" =
  Explore_testing.explore ~max_steps:12 {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       procedure division.
           perform until I = 0
             display "loop"
           end-perform
           display "done".
  |};
  [%expect {|
    "done" (status 0)
    "loop", "done" (status 0)
    Error: Step budget exhausted (12 steps executed)

    Error: Step budget exhausted (12 steps executed) |}]

let%expect_test "exit-status" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       procedure division.
           if I = 1 then
             stop I
           end-if
           goback.
  |};
  [%expect {|
    (status I)
    (status 0) |}]

let%expect_test "reentry" =
  Explore_testing.reenter {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       procedure division.
           goback.
  |};
  [%expect {| WORKING-STORAGE initializations: 1 |}]

let%expect_test "subscript-checks" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       01 X.
          02 T          PIC X OCCURS 3.
       procedure division.
           display T (I)
           display "end".
  |};
  [%expect {|
    prog.cob:9.22-9.23:
       6          01 X.
       7             02 T          PIC X OCCURS 3.
       8          procedure division.
       9 >            display T (I)
    ----                         ^
      10              display "end".
      11
    Error: Bound error: subscript out of bounds

    prog.cob:9.22-9.23:
       6          01 X.
       7             02 T          PIC X OCCURS 3.
       8          procedure division.
       9 >            display T (I)
    ----                         ^
      10              display "end".
      11
    Error: Bound error: subscript out of bounds

    T IN X, "end" (status 0) |}]

let%expect_test "refmod-checks" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       77 X             PIC X(3).
       procedure division.
           display X (I:)
           display "end".
  |};
  [%expect {|
    prog.cob:8.22-8.23:
       5          77 I             PIC 9.
       6          77 X             PIC X(3).
       7          procedure division.
       8 >            display X (I:)
    ----                         ^
       9              display "end".
      10
    Error: Bound error: invalid reference modification

    prog.cob:8.22-8.23:
       5          77 I             PIC 9.
       6          77 X             PIC X(3).
       7          procedure division.
       8 >            display X (I:)
    ----                         ^
       9              display "end".
      10
    Error: Bound error: invalid reference modification

    X, "end" (status 0) |}]

let%expect_test "zero-divide-checks" =
  Explore_testing.explore {|
       program-id. prog.
       data division.
       working-storage section.
       77 D             PIC 9.
       77 X             PIC 9.
       procedure division.
           compute X = 6 / D
           display "end".
  |} ~fatal_exceptions:begin function
    | Size Division_by_zero -> true
    | e -> Cir_builder.Types.default_fatal_exceptions e
  end;
  [%expect {|
    prog.cob:8.23-8.28:
       5          77 D             PIC 9.
       6          77 X             PIC 9.
       7          procedure division.
       8 >            compute X = 6 / D
    ----                          ^^^^^
       9              display "end".
      10
    Error: Size error: division by zero

    "end" (status 0) |}]
