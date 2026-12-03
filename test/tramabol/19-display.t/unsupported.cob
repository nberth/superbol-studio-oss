       program-id. prog.
       data division.
       working-storage section.
       01 V             PIC X(8).
       procedure division.
           display V "x" upon environment-name
           display V at 0101
           stop run.
