       program-id. prog.
       data division.
       working-storage section.
       01 S             PIC X(8)  VALUE "abcdefgh".
       procedure division.
           inspect S replacing all "a" by "A" before "c" or "d"
           stop run.
