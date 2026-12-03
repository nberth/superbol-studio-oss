  $ printf 'hello world\n42\nlast' | tramabol input.cob
  [hello] 042
  eof
  [last ]
  eof
  [     ]
  Terminated with status: 0
  $ COB_CURRENT_DATE="2026/12/03 10:20:30" tramabol dates.cob
  261203 20261203 26337 2026337 4 102030  
  Terminated with status: 0
  $ TRAMABOL_TEST_VAR=foo tramabol env.cob a1 b2
  set
  [foo     ]
  unset
  [a1 b2               ]
  [a1      ]
  [b2      ]
  no more arguments
  Terminated with status: 0
  $ tramabol unsupported.cob
  unsupported.cob:6.11-6.32:
     3          working-storage section.
     4          01 N             PIC 9(3).
     5          procedure division.
     6 >            accept N from columns
  ----              ^^^^^^^^^^^^^^^^^^^^^
     7              stop run.
  Error: unsupported statement
  [1]
