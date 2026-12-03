  $ tramabol inspect.cob
  003
  002 006
  004
  [  AbcAbc--AXbc  -x  ]
  [**abcaBC--aXbc  -x  ]
  [  abcabc--aX.....x  ]
  [  abcabc--xXyz  -x  ]
  007 [  abCabC--aXbC  -x  ]
  aabbaacc
  zzbbzzcc
  [  12C1bC--aXbC  -x  ]
  -9209
  Terminated with status: 0
  $ tramabol or.cob
  or.cob:6.11-6.63:
     3          working-storage section.
     4          01 S             PIC X(8)  VALUE "abcdefgh".
     5          procedure division.
     6 >            inspect S replacing all "a" by "A" before "c" or "d"
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
     7              stop run.
  Error: unsupported statement
  [1]
