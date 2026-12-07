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


(** Shapes of the CIR of statements that are split into several IR
    statements. *)

let%expect_test "move-constant-source" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       01 T.
          05 A          PIC 9 OCCURS 5.
       procedure division.
           move 4 to I, A(I).
  |};
  [%expect{|
    0:
      move 4 to I
      if I < 1 then 1 else 2
    1:
      fatal subscript
    2:
      if I > 5 then 1 else 3
    3:
      move 4 to A IN T(I)
      stop |}]

let%expect_test "move-source-copied" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       77 L             PIC 9.
       77 S             PIC X(6).
       77 R             PIC X(6).
       procedure division.
           move S(I:L) to I, R.
  |};
  [%expect{|
    0:
      move S to -TMP-1
      move I(1:) to -TMP-2(1:)
      move L(1:) to -TMP-3(1:)
      if -TMP-2 < 1 then 1 else 2
    1:
      fatal refmod offset
    2:
      if -TMP-2 > 6 then 1 else 3
    3:
      if -TMP-3 < 1 then 4 else 5
    4:
      fatal refmod length
    5:
      if (-TMP-2 + -TMP-3) > 7 then 4 else 6
    6:
      move -TMP-1(-TMP-2:-TMP-3) to I
      if -TMP-2 < 1 then 7 else 8
    7:
      fatal refmod offset
    8:
      if -TMP-2 > 6 then 7 else 9
    9:
      if -TMP-3 < 1 then 10 else 11
    10:
      fatal refmod length
    11:
      if (-TMP-2 + -TMP-3) > 7 then 10 else 12
    12:
      move -TMP-1(-TMP-2:-TMP-3) to R
      stop |}]

let%expect_test "add-several-targets" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 I             PIC 9.
       01 T.
          05 C          PIC 99 OCCURS 5.
       procedure division.
           add C(I) to I, C(I).
  |};
  [%expect{|
    0:
      if I < 1 then 1 else 2
    1:
      fatal subscript
    2:
      if I > 5 then 1 else 3
    3:
      add C IN T(I) to I
      if I < 1 then 4 else 5
    4:
      fatal subscript
    5:
      if I > 5 then 4 else 6
    6:
      if I < 1 then 7 else 8
    7:
      fatal subscript
    8:
      if I > 5 then 7 else 9
    9:
      add C IN T(I) to C IN T(I)
      stop |}]

let%expect_test "add-several-targets-handled" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 9.
       77 B             PIC 9.
       procedure division.
           add 1 to A, B
             on size error display "error"
             not on size error display "ok".
  |};
  [%expect{|
    0:
      move 0 to -TMP-1
      add 1 to A (keep on size error)
      record (Size_condition Any_size_error) in -TMP-1
      add 1 to B (keep on size error)
      record (Size_condition Any_size_error) in -TMP-1
      if -TMP-1 = 1 then 2 else 3
    1:
      stop
    2:
      display "error"
      goto 1
    3:
      display "ok"
      goto 1 |}]

let%expect_test "add-one-target-handled" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 9.
       procedure division.
           add 1 to A
             on size error display "error".
  |};
  [%expect{|
    0:
      add 1 to A (keep on size error)
      if raised (Size_condition Any_size_error) then 2 else 1
    1:
      stop
    2:
      display "error"
      goto 1 |}]

let%expect_test "compute-several-targets" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 9.
       77 B             PIC 9.
       77 C             PIC 9.
       procedure division.
           compute A, B rounded = (A + C) * 2
             on size error display "error".
  |};
  [%expect{|
    0:
      move 0 to -TMP-1
      r0 := ((A + C) * 2)
      record (Size_condition Any_size_error) in -TMP-1
      store r0 into A (keep on size error)
      record (Size_condition Any_size_error) in -TMP-1
      store r0 into B rounded (keep on size error)
      record (Size_condition Any_size_error) in -TMP-1
      if -TMP-1 = 1 then 2 else 1
    1:
      stop
    2:
      display "error"
      goto 1 |}]

let%expect_test "divide-checked" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 9.
       77 B             PIC 9.
       77 D             PIC 9.
       procedure division.
           divide D into A, B.
  |} ~fatal_exceptions:begin function
    | Size _ -> true
    | e -> Cir_builder.Types.default_fatal_exceptions e
  end;
  [%expect{|
    0:
      if D = 0 then 1 else 2
    1:
      fatal division by zero
    2:
      divide D into A
      if raised (Size_condition Any_size_error) then 3 else 4
    3:
      fatal size error
    4:
      if D = 0 then 5 else 6
    5:
      fatal division by zero
    6:
      divide D into B
      if raised (Size_condition Any_size_error) then 7 else 8
    7:
      fatal size error
    8:
      stop |}]

let%expect_test "divide-remainder" =
  Explore_testing.show_cir {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 99.
       77 D             PIC 9.
       77 Q             PIC 9.
       77 R             PIC 9.
       procedure division.
           divide D into A giving Q remainder R.
  |};
  [%expect{|
    0:
      move A(1:) to -TMP-1(1:)
      move D(1:) to -TMP-2(1:)
      compute Q = (-TMP-1 / -TMP-2)
      remainder of -TMP-1 / -TMP-2 (scale of -TMP-3) into R
      stop |}]

let%expect_test "divide-remainder-iso-handled" =
  Explore_testing.show_cir ~iso_remainder:true {|
       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 99.
       77 D             PIC 9.
       77 Q             PIC 9.
       77 R             PIC 9.
       procedure division.
           divide D into A giving Q remainder R
             on size error display "error".
  |};
  [%expect{|
    0:
      move 0 to -TMP-4
      move A(1:) to -TMP-1(1:)
      move D(1:) to -TMP-2(1:)
      compute Q = (-TMP-1 / -TMP-2) (keep on size error)
      record (Size_condition Any_size_error) in -TMP-4
      if -TMP-4 = 1 then 3 else 4
    1:
      stop
    2:
      display "error"
      goto 1
    3:
      if -TMP-4 = 1 then 2 else 1
    4:
      remainder of -TMP-1 / -TMP-2 (scale of -TMP-3) into R (keep on size error)
      record (Size_condition Any_size_error) in -TMP-4
      goto 3 |}]
