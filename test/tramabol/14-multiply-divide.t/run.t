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
  Error: Division by zero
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
  Error: Division by zero
  [1]
  $ tramabol remainder.cob
  remainder.cob:8.11-8.45:
     5          77 Q             PIC 99.
     6          77 R             PIC 99.
     7          procedure division.
     8 >            divide A by 2 giving Q remainder R
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
     9              stop run.
  Error: unsupported statement
  [1]
