       program-id. prog.
       data division.
       working-storage section.
       01 G.
          02 A          PIC X(3).
          02 FILLER     PIC X.
       procedure division.
           initialize G with filler
           stop run.
