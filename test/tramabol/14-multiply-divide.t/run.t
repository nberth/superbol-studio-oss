  $ tramabol multiply.cob
  +021.0 +28
  -052.5
  -017.5 -18
  size error 07
  no size error 14
  10
  Terminated with status: 0
  $ tramabol divide.cob
  +02.50 +02
  +01.7 +02
  +01.7
  size error 07
  size error +01.7
  07
  Terminated with status: 0
  $ tramabol divide.cob --fatal-division-by-zero
  +02.50 +02
  +01.7 +02
  +01.7
  size error 07
  size error +01.7
  divide.cob:24.11-24.26:
    21                on size error display "size error " Q
    22                not on size error display "KO"
    23              end-divide
    24 >            divide Z into A
  ----              ^^^^^^^^^^^^^^^
    25              display A
    26              stop run.
  Error: Size error: division by zero
  [1]
  $ tramabol fatal.cob
  guarded 71
  guarded 60
  unguarded
  72
  20
  Terminated with status: 0
  $ tramabol fatal.cob --fatal-size-error
  guarded 71
  guarded 60
  unguarded
  72
  fatal.cob:20.11-20.28:
    17              display "unguarded"
    18              add 1 to X
    19              display X
    20 >            compute X = A * 2
  ----              ^^^^^^^^^^^^^^^^^
    21              display X
    22              stop run.
  Error: Size error
  [1]
  $ tramabol divide.cob --fatal-size-error
  +02.50 +02
  +01.7 +02
  +01.7
  size error 07
  size error +01.7
  divide.cob:24.11-24.26:
    21                on size error display "size error " Q
    22                not on size error display "KO"
    23              end-divide
    24 >            divide Z into A
  ----              ^^^^^^^^^^^^^^^
    25              display A
    26              stop run.
  Error: Size error: division by zero
  [1]
  $ tramabol remainder.cob
  +03 +1.0
  +04 +1.5
  +04 +1.0
  -03 -1.0
  5 000030000
  size error 5 +1.0
  size error -03 +1.0
  -03 +1.0
  Terminated with status: 0
  $ tramabol remainder.cob --fatal-division-by-zero
  +03 +1.0
  +04 +1.5
  +04 +1.0
  -03 -1.0
  5 000030000
  size error 5 +1.0
  size error -03 +1.0
  remainder.cob:31.11-31.45:
    28                on size error display "size error " Q " " R
    29                not on size error display "KO"
    30              end-divide
    31 >            divide A by Z giving Q remainder R
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    32              display Q " " R
    33              stop run.
  Error: Size error: division by zero
  [1]
  $ tramabol remainder.cob --iso-remainder
  +03 +1.0
  +04 +1.5
  +04 +1.0
  -03 -1.0
  5 000030000
  size error 5 -1.0
  size error -03 -1.0
  -03 -1.0
  Terminated with status: 0
  $ tramabol remainder-multiple.cob
  remainder-multiple.cob:8.11-8.48:
     5          77 Q2            PIC 99.
     6          77 R             PIC 99.
     7          procedure division.
     8 >            divide 7 by 2 giving Q Q2 remainder R
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
     9              stop run.
  Error: unsupported statement
  [1]
