       program-id. prog.
       data division.
       working-storage section.
       01 X             PIC X(6)  VALUE "abcdef".
       01 Y             PIC X(3).
       procedure division.
           move X (2:3) to Y
           display Y X (5:)
           stop run.
