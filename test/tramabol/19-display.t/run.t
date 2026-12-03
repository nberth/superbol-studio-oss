  $ tramabol upon.cob a1 b2 c3 2>/dev/null
  to sysout
  to console and more
  OK
  [bar     ]
  [b2      ]
  [x y z               ]
  $ tramabol upon.cob a1 b2 c3 2>&1 >/dev/null
  to syserr
  Terminated with status: 0
  $ tramabol exception.cob
  no name
  x
  OK
  Terminated with status: 0
  $ tramabol unsupported.cob
  unsupported.cob:6.11-6.46:
     3          working-storage section.
     4          01 V             PIC X(8).
     5          procedure division.
     6 >            display V "x" upon environment-name
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
     7              display V at 0101
     8              stop run.
  Error: unsupported statement
  unsupported.cob:7.11-7.28:
     4          01 V             PIC X(8).
     5          procedure division.
     6              display V "x" upon environment-name
     7 >            display V at 0101
  ----              ^^^^^^^^^^^^^^^^^
     8              stop run.
  Error: unsupported statement
  [1]
