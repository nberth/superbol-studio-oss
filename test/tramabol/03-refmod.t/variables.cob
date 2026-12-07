       program-id. prog.
       data division.
       working-storage section.
       77 X               PIC X(4)   VALUE "ABCD".
       77 Y               PIC X(4).
       77 I               PIC 9      VALUE 2.
       77 L               PIC 9      VALUE 2.
       procedure division.
           move X (I:L) to Y
           display Y
           move 4 to L
           move X (I:L) to Y
           display Y
           stop run.
