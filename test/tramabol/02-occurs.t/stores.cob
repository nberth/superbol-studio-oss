       program-id. prog.
       data division.
       working-storage section.
       >>DEFINE CHECK AS PARAMETER
       77 I               PIC 9      VALUE 0.
       01 X.
          02 T            PIC 9      OCCURS 3 VALUE 0.
       procedure division.
           move 1 to I T (I)
           display I " " X
           add 1 to I T (I)
           display I " " X
           move 4 to I
       >>IF   CHECK = 0
           if T (I) = 1 display "KO" end-if
       >>ELSE
           perform until T (I) = 1
             display "KO"
           end-perform
       >>END-IF
           stop run.
