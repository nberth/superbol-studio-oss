  $ tramabol initialize.cob
  [abc042   |t7t7t7ab]
  [   000  0* 0 0 0  ]
  [***005*****5*5*5**]
  [xyz*******x*x*x*Z ]
  [abc042****t7t7t7ab]
  [   042  0* 7 7 7  ]
  [************ 0****]
  [   ************0**]
  Terminated with status: 0
  $ tramabol filler.cob
  filler.cob:8.11-8.35:
     5             02 A          PIC X(3).
     6             02 FILLER     PIC X.
     7          procedure division.
     8 >            initialize G with filler
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^
     9              stop run.
  Error: unsupported statement
  [1]
