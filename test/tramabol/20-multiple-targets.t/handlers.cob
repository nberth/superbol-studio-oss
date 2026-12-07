       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITH3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 A PIC 99.
       01 B PIC 99.
       01 C PIC 99.
       01 Z PIC 9.
       01 T.
          05 E PIC 99 OCCURS 5.
       PROCEDURE DIVISION.
      *    size error on the first, the last, and no target
           MOVE 95 TO A. MOVE 1 TO B. MOVE 2 TO C.
           ADD 10 TO A, B, C
             ON SIZE ERROR DISPLAY "H1 err " A " " B " " C
             NOT ON SIZE ERROR DISPLAY "H1 ok " A " " B " " C.
           MOVE 1 TO A. MOVE 2 TO B. MOVE 95 TO C.
           ADD 10 TO A, B, C
             ON SIZE ERROR DISPLAY "H2 err " A " " B " " C
             NOT ON SIZE ERROR DISPLAY "H2 ok " A " " B " " C.
           MOVE 1 TO A. MOVE 2 TO B. MOVE 3 TO C.
           ADD 10 TO A, B, C
             ON SIZE ERROR DISPLAY "H3 err " A " " B " " C
             NOT ON SIZE ERROR DISPLAY "H3 ok " A " " B " " C.
      *    only NOT ON SIZE ERROR, with an error
           MOVE 95 TO A. MOVE 1 TO B.
           ADD 10 TO A, B
             NOT ON SIZE ERROR DISPLAY "H4 ok " A " " B
           END-ADD.
           DISPLAY "H4 " A " " B.
      *    division by zero on all targets
           MOVE 10 TO A. MOVE 20 TO B. MOVE 0 TO Z.
           DIVIDE Z INTO A, B
             ON SIZE ERROR DISPLAY "H5 err " A " " B.
      *    subtract, multiply, divide with dependent subscripts
           MOVE 3 TO I. MOVE "0102030405" TO T.
           SUBTRACT 1 FROM I, E(I).
           DISPLAY "H6 " I " " T.
           MOVE 1 TO I. MOVE "0102030405" TO T.
           MULTIPLY 3 BY I, E(I).
           DISPLAY "H7 " I " " T.
           MOVE 8 TO I. MOVE "0102030405" TO T.
           DIVIDE 2 INTO I, E(I).
           DISPLAY "H8 " I " " T.
      *    handler then a second statement reusing the flag
           MOVE 95 TO A. MOVE 1 TO B.
           ADD 10 TO A, B
             ON SIZE ERROR
               ADD 1 TO B, C
                 ON SIZE ERROR DISPLAY "H9 inner err"
                 NOT ON SIZE ERROR DISPLAY "H9 inner ok " B " " C
               END-ADD
           END-ADD.
           STOP RUN.
