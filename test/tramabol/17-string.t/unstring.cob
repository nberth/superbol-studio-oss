       program-id. prog.
       data division.
       working-storage section.
       01 S             PIC X(20) VALUE "ab,cd;;ef,,gh ij".
       01 X             PIC X(4).
       01 Y             PIC X(4).
       01 Z             PIC X(4).
       01 DX            PIC X(2).
       01 DY            PIC X(2).
       01 CX            PIC 99.
       01 CY            PIC 99.
       01 P             PIC 99.
       01 N             PIC 99.
       01 Q             PIC 9(4).
       01 R             PIC X(5)  VALUE "12/34".
       procedure division.
           unstring S delimited by "," or ";" into X Y Z
           display "[" X "|" Y "|" Z "]"
           unstring S delimited by all "," or all ";"
             into X delimiter in DX count in CX
                  Y delimiter in DY count in CY
                  Z
           display "[" X "|" Y "|" Z "] [" DX "|" DY "] " CX " " CY
           move 4 to P
           move 0 to N
           unstring S delimited by ";" or space
             into X Y Z with pointer P tallying in N
           display "[" X "|" Y "|" Z "] " P " " N
           unstring S into X Y
             on overflow display "overflow"
             not on overflow display "no overflow"
           end-unstring
           display "[" X "|" Y "]"
           unstring R delimited by "/" into Q X
             on overflow display "overflow"
             not on overflow display "no overflow"
           end-unstring
           display Q " [" X "]"
           stop run.
