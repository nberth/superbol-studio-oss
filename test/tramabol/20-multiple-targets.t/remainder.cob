       IDENTIFICATION DIVISION.
       PROGRAM-ID. REM2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9.
       01 Q2 PIC 9V9.
       01 R PIC 99.
       01 R2 PIC 9V99.
       01 A PIC 999.
       01 B PIC 99.
       01 I PIC 9.
       01 Z PIC 9.
       01 T.
          05 RR PIC 99 OCCURS 5.
       PROCEDURE DIVISION.
      *    quotient size error, handled
           MOVE 7 TO Q. MOVE 77 TO R.
           DIVIDE 3 INTO 100 GIVING Q REMAINDER R
             ON SIZE ERROR DISPLAY "D1 err " Q " " R
             NOT ON SIZE ERROR DISPLAY "D1 ok " Q " " R.
      *    quotient size error, not handled
           MOVE 7 TO Q. MOVE 77 TO R.
           DIVIDE 3 INTO 100 GIVING Q REMAINDER R.
           DISPLAY "D2 " Q " " R.
      *    no error
           DIVIDE 3 INTO 20 GIVING Q REMAINDER R
             ON SIZE ERROR DISPLAY "D3 err " Q " " R
             NOT ON SIZE ERROR DISPLAY "D3 ok " Q " " R.
      *    remainder subscript set by the quotient
           MOVE 1 TO I. MOVE ZERO TO T.
           DIVIDE 2 INTO 7 GIVING I REMAINDER RR(I).
           DISPLAY "D4 " I " " T.
      *    quotient overwrites the dividend and divisor
           MOVE 100 TO A. MOVE 7 TO B.
           DIVIDE B INTO A GIVING B REMAINDER R.
           DISPLAY "D5 " B " " R.
           MOVE 100 TO A. MOVE 7 TO B.
           DIVIDE A BY B GIVING A REMAINDER R.
           DISPLAY "D6 " A " " R.
      *    scaled quotient, rounded quotient
           DIVIDE 3 INTO 10 GIVING Q2 REMAINDER R2.
           DISPLAY "D7 " Q2 " " R2.
           DIVIDE 3 INTO 2 GIVING Q ROUNDED REMAINDER R2.
           DISPLAY "D8 " Q " " R2.
      *    negative operands
           DIVIDE -3 INTO 10 GIVING Q REMAINDER R.
           DISPLAY "D9 " Q " " R.
      *    division by zero
           MOVE 7 TO Q. MOVE 77 TO R. MOVE 0 TO Z.
           DIVIDE Z INTO 10 GIVING Q REMAINDER R
             ON SIZE ERROR DISPLAY "D10 err " Q " " R
             NOT ON SIZE ERROR DISPLAY "D10 ok " Q " " R.
           DIVIDE Z INTO 10 GIVING Q REMAINDER R.
           DISPLAY "D11 " Q " " R.
      *    remainder size error
           MOVE 7 TO Q. MOVE 0 TO R2.
           DIVIDE 7 INTO 98 GIVING Q REMAINDER R2
             ON SIZE ERROR DISPLAY "D12 err " Q " " R2
             NOT ON SIZE ERROR DISPLAY "D12 ok " Q " " R2.
           MOVE 1 TO B.
           DIVIDE 3 INTO 250 GIVING B REMAINDER Z
             ON SIZE ERROR DISPLAY "D13 err " B " " Z
             NOT ON SIZE ERROR DISPLAY "D13 ok " B " " Z.
           STOP RUN.
