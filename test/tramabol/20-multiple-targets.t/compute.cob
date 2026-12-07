       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 A PIC 99.
       01 B PIC 99V99.
       01 C PIC 9.
       01 Z PIC 9.
       01 T.
          05 E PIC 99 OCCURS 5.
       PROCEDURE DIVISION.
      *    target subscript after an earlier target is stored
           MOVE 1 TO I. MOVE ZERO TO T.
           COMPUTE I, E(I) = 3.
           DISPLAY "C1 " I " " T.
      *    expression evaluated once, at full precision
           MOVE 7 TO A.
           COMPUTE A, B ROUNDED = A / 3.
           DISPLAY "C2 " A " " B.
      *    size error on one target only
           MOVE 1 TO A. MOVE 1 TO B. MOVE 1 TO C.
           COMPUTE A, C, B = 42
             ON SIZE ERROR DISPLAY "C3 err " A " " B " " C
             NOT ON SIZE ERROR DISPLAY "C3 ok " A " " B " " C.
           COMPUTE A, B = 42
             ON SIZE ERROR DISPLAY "C4 err " A " " B
             NOT ON SIZE ERROR DISPLAY "C4 ok " A " " B.
      *    division by zero, handled
           MOVE 1 TO A. MOVE 1 TO B. MOVE 0 TO Z.
           COMPUTE A, B = 5 / Z
             ON SIZE ERROR DISPLAY "C5 err " A " " B
             NOT ON SIZE ERROR DISPLAY "C5 ok " A " " B.
      *    division by zero, not handled
           MOVE 1 TO A. MOVE 1 TO B.
           COMPUTE A, B = 5 / Z.
           DISPLAY "C6 " A " " B.
      *    size error, not handled (truncation)
           COMPUTE A, C = 42.
           DISPLAY "C7 " A " " C.
      *    GIVING forms
           MOVE 1 TO I. MOVE ZERO TO T.
           DIVIDE 8 BY 2 GIVING I, E(I).
           DISPLAY "C9 " I " " T.
           STOP RUN.
