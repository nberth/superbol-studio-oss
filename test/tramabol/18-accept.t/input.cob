       program-id. prog.
       data division.
       working-storage section.
       01 X             PIC X(5).
       01 N             PIC 9(3).
       procedure division.
           accept X
           accept N from sysin
           display "[" X "] " N
           accept X
             on exception display "eof" end-display
             not on exception display "not eof" end-display
           end-accept
           display "[" X "]"
           accept X
             on exception display "eof" end-display
             not on exception display "not eof" end-display
           end-accept
           display "[" X "]"
           stop run.
