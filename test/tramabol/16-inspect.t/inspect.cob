       program-id. prog.
       data division.
       working-storage section.
       01 S             PIC X(20) VALUE "  abcabc--aXbc  -x".
       01 W             PIC X(20).
       01 C             PIC 9(3).
       01 D             PIC 9(3).
       01 P             PIC X(2)  VALUE "bc".
       01 T.
          02 E          PIC X(4)  OCCURS 2 VALUE "aabb".
       01 N             PIC S9(4) VALUE -1201.
       01 I             PIC 9     VALUE 2.
       procedure division.
           inspect S tallying C for all "bc"
           display C
           move 0 to C
           inspect S tallying C for leading space
                              D for characters before "-"
           display C " " D
           move 0 to C
           inspect S tallying C for all P after initial "-"
                                    all "a" before initial "X"
           display C
           move S to W
           inspect W replacing all "a" by "A"
           display "[" W "]"
           move S to W
           inspect W replacing leading space by "*"
                               first "bc" by "BC" after "c"
           display "[" W "]"
           move S to W
           inspect W replacing characters by "." after "X"
                                                before "x"
           display "[" W "]"
           move S to W
           inspect W converting "abc" to "xyz" after "-"
           display "[" W "]"
           move S to W
           inspect W tallying C for all "c"
                     replacing all "c" by "C"
           display C " [" W "]"
           inspect E (I) replacing all "b" by "c"
           display T
           inspect T converting "a" to all "z"
           display T
           inspect W (3:4) converting "abc" to "123"
           display "[" W "]"
           inspect N replacing all "1" by "9"
           display N
           stop run.
