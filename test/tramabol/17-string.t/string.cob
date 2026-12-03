       program-id. prog.
       data division.
       working-storage section.
       01 A             PIC X(8)  VALUE "abc def".
       01 B             PIC X(5)  VALUE "12,34".
       01 S             PIC X(16).
       01 P             PIC 99.
       01 T.
          02 E          PIC X(3)  OCCURS 3.
       procedure division.
           move all "." to S
           string A delimited by space
                  "-" B delimited by ","
                  "|" into S
           display "[" S "]"
           move all "." to S
           move 3 to P
           string A B delimited by size into S with pointer P
           display "[" S "] " P
           move all "." to S
           string A A A delimited by size into S
             on overflow display "overflow"
             not on overflow display "no overflow"
           end-string
           display "[" S "]"
           move all "." to S
           string "xy" delimited by size into S
             on overflow display "overflow"
             not on overflow display "no overflow"
           end-string
           display "[" S "]"
           move 20 to P
           string "xy" delimited by size into S with pointer P
             on overflow display "bad pointer"
           end-string
           display "[" S "] " P
           move "ab" to E (1)
           string E (1) delimited by space "!" into E (2)
           display T
           stop run.
