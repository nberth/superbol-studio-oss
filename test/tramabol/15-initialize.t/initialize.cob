       program-id. prog.
       data division.
       working-storage section.
       01 G.
          02 A          PIC X(3)  VALUE "abc".
          02 N          PIC 9(3)  VALUE 42.
          02 E          PIC ZZ9.
          02 FILLER     PIC X     VALUE "|".
          02 T          OCCURS 3.
             03 TA      PIC X     VALUE "t".
             03 TN      PIC 9     VALUE 7.
          02 B          PIC A(2)  VALUE "ab".
       77 S             PIC X(4)  VALUE "xyzw".
       77 I             PIC 9     VALUE 2.
       procedure division.
           display "[" G "]"
           move all "*" to G
           initialize G
           display "[" G "]"
           move all "*" to G
           initialize G replacing numeric data by 5
           display "[" G "]"
           move all "*" to G
           initialize G replacing alphanumeric data by S
                              alphabetic data by "Z"
           display "[" G "]"
           move all "*" to G
           initialize G all to value
           display "[" G "]"
           move all "*" to G
           initialize G numeric to value then to default
           display "[" G "]"
           move all "*" to G
           initialize T (I)
           display "[" G "]"
           move all "*" to G
           initialize TN (3) A
           display "[" G "]"
           stop run.
