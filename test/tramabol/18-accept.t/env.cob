       program-id. prog.
       data division.
       working-storage section.
       01 V             PIC X(8).
       01 A             PIC X(8).
       01 C             PIC X(20).
       procedure division.
           accept V from environment "TRAMABOL_TEST_VAR"
             on exception display "unset" end-display
             not on exception display "set" end-display
           end-accept
           display "[" V "]"
           accept V from environment "TRAMABOL_UNSET_VAR"
             on exception display "unset" end-display
             not on exception display "set" end-display
           end-accept
           accept C from command-line
           display "[" C "]"
           accept A from argument-value
           display "[" A "]"
           accept A from argument-value
           display "[" A "]"
           accept A from argument-value
             on exception display "no more arguments" end-display
           end-accept
           stop run.
