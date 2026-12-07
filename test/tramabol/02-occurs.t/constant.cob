       program-id. prog.
       data division.
       working-storage section.
       01 G.
          02 T          PIC X     OCCURS 3.
       procedure division.
           move "a" to T (3)
           initialize G
           display "[" G "]"
           stop run.
