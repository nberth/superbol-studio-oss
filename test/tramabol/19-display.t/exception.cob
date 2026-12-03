       program-id. prog.
       procedure division.
           display "bar" upon environment-value
             on exception display "no name" end-display
             not on exception display "set" end-display
           end-display
           display "x" upon sysout
             on exception display "KO" end-display
             not on exception display "OK" end-display
           end-display
           stop run.
