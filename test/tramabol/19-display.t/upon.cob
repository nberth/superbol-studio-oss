       program-id. prog.
       data division.
       working-storage section.
       01 V             PIC X(8).
       01 A             PIC X(8).
       01 C             PIC X(20).
       procedure division.
           display "to sysout" upon sysout
           display "to syserr" upon syserr
           display "to console " upon console with no advancing
           display "and more"
           display "TRAMABOL_VAR" upon environment-name
           display "bar" upon environment-value
             on exception display "KO" end-display
             not on exception display "OK" end-display
           end-display
           accept V from environment "TRAMABOL_VAR"
           display "[" V "]"
           display 2 upon argument-number
           accept A from argument-value
           display "[" A "]"
           display "x y z" upon command-line
           accept C from command-line
           display "[" C "]"
           stop run.
