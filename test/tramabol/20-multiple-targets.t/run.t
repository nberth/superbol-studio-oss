Moves with several targets; the outputs are the ones of cobc 3.3 and 4.0.

  $ tramabol move.cob
  M1 4 00040
  M2 5 5 52005
  M3 2 22345
  M4 ab3de
  Terminated with status: 0
  $ tramabol aliasing.cob
  N1 00 bcd   
  N2 bcd    bcd   
  N3 12ab 12ab
  N4 12ab 12ab
  N5 -1234 -1234 1234
  N6 -00567 -00567 0567
  N7 1 112233 11    
  N8 1234 1234
  Terminated with status: 0
  $ tramabol arith.cob
  B1 3 0200140000
  B2 10 11
  B3 10 06
  Terminated with status: 0
  $ tramabol handlers.cob
  H1 err 95 11 12
  H2 err 11 12 95
  H3 ok 11 12 13
  H4 95 11
  H5 err 10 20
  H6 2 0101030405
  H7 3 0102090405
  H8 4 0102030205
  H9 inner ok 12 14
  Terminated with status: 0
  $ tramabol compute.cob
  C1 3 0000030000
  C2 02 02.33
  C3 err 42 42.00 1
  C4 ok 42 42.00
  C5 err 01 01.00
  C6 01 01.00
  C7 42 2
  C9 4 0000000400
  Terminated with status: 0
  $ tramabol compute.cob --fatal-division-by-zero
  C1 3 0000030000
  C2 02 02.33
  C3 err 42 42.00 1
  C4 ok 42 42.00
  C5 err 01 01.00
  compute.cob:36.26-36.31:
    33                NOT ON SIZE ERROR DISPLAY "C5 ok " A " " B.
    34         *    division by zero, not handled
    35              MOVE 1 TO A. MOVE 1 TO B.
    36 >            COMPUTE A, B = 5 / Z.
  ----                             ^^^^^
    37              DISPLAY "C6 " A " " B.
    38         *    size error, not handled (truncation)
  Error: Size error: division by zero
  [1]
  $ tramabol compute.cob --fatal-size-error
  C1 3 0000030000
  C2 02 02.33
  C3 err 42 42.00 1
  C4 ok 42 42.00
  C5 err 01 01.00
  compute.cob:36.26-36.31:
    33                NOT ON SIZE ERROR DISPLAY "C5 ok " A " " B.
    34         *    division by zero, not handled
    35              MOVE 1 TO A. MOVE 1 TO B.
    36 >            COMPUTE A, B = 5 / Z.
  ----                             ^^^^^
    37              DISPLAY "C6 " A " " B.
    38         *    size error, not handled (truncation)
  Error: Size error: division by zero
  [1]
  $ tramabol fatal.cob
  guarded 42 0
  05 5
  42 2
  Terminated with status: 0
  $ tramabol fatal.cob --fatal-size-error
  guarded 42 0
  05 5
  fatal.cob:13.11-13.28:
    10              MOVE 0 TO A C.
    11              ADD 5 TO A, C.
    12              DISPLAY A " " C.
    13 >            COMPUTE A, C = 42.
  ----              ^^^^^^^^^^^^^^^^^
    14              DISPLAY A " " C.
    15              STOP RUN.
  Error: Size error
  [1]
  $ tramabol remainder.cob
  D1 err 7 01
  D2 3 01
  D3 ok 6 02
  D4 3 0000010000
  D5 14 02
  D6 014 02
  D7 3.3 0.10
  D8 1 2.00
  D9 3 01
  D10 err 7 77
  D11 7 77
  D12 err 7 0.00
  D13 ok 83 1
  Terminated with status: 0
  $ tramabol remainder.cob --iso-remainder
  D1 err 7 77
  D2 3 01
  D3 ok 6 02
  D4 3 0000010000
  D5 14 02
  D6 014 02
  D7 3.3 0.10
  D8 1 2.00
  D9 3 01
  D10 err 7 77
  D11 7 77
  D12 err 7 0.00
  D13 ok 83 1
  Terminated with status: 0
  $ tramabol remainder.cob --fatal-division-by-zero
  D1 err 7 01
  D2 3 01
  D3 ok 6 02
  D4 3 0000010000
  D5 14 02
  D6 014 02
  D7 3.3 0.10
  D8 1 2.00
  D9 3 01
  D10 err 7 77
  remainder.cob:53.11-53.48:
    50              DIVIDE Z INTO 10 GIVING Q REMAINDER R
    51                ON SIZE ERROR DISPLAY "D10 err " Q " " R
    52                NOT ON SIZE ERROR DISPLAY "D10 ok " Q " " R.
    53 >            DIVIDE Z INTO 10 GIVING Q REMAINDER R.
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    54              DISPLAY "D11 " Q " " R.
    55         *    remainder size error
  Error: Size error: division by zero
  [1]
  $ tramabol remainder.cob --fatal-size-error
  D1 err 7 01
  remainder.cob:23.11-23.49:
    20                NOT ON SIZE ERROR DISPLAY "D1 ok " Q " " R.
    21         *    quotient size error, not handled
    22              MOVE 7 TO Q. MOVE 77 TO R.
    23 >            DIVIDE 3 INTO 100 GIVING Q REMAINDER R.
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    24              DISPLAY "D2 " Q " " R.
    25         *    no error
  Error: Size error
  [1]
  $ tramabol zero-divisor.cob
  Z1 2 10020
  Terminated with status: 0
  $ tramabol zero-divisor.cob --fatal-division-by-zero
  zero-divisor.cob:11.11-11.35:
     8          PROCEDURE DIVISION.
     9         *    the first target makes the divisor of the second zero
    10              MOVE 4 TO I. MOVE "10020" TO T.
    11 >            DIVIDE E(I) INTO I, E(I).
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^
    12              DISPLAY "Z1 " I " " T.
    13              STOP RUN.
  Error: Size error: division by zero
  [1]

Subscripts of later targets use what earlier targets stored; cobc -debug
reports the same out-of-bounds subscripts.

  $ tramabol bound-move.cob
  bound-move.cob:9.26-9.27:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            MOVE 9 TO I, A(I).
  ----                             ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
  $ tramabol bound-add.cob
  bound-add.cob:9.25-9.26:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            ADD 8 TO I, A(I).
  ----                            ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
  $ tramabol bound-compute.cob
  bound-compute.cob:9.24-9.25:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            COMPUTE I, A(I) = 9.
  ----                           ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
  $ tramabol bound-remainder.cob
  bound-remainder.cob:9.49-9.50:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            DIVIDE 2 INTO 19 GIVING I REMAINDER A(I).
  ----                                                    ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
