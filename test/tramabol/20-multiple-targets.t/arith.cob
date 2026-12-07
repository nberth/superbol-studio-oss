       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITH2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 A PIC 99.
       01 B PIC 99.
       01 T.
          05 C PIC 99 OCCURS 5.
       PROCEDURE DIVISION.
      *    operand subscript depends on an earlier target
           MOVE 1 TO I. MOVE "0200070000" TO T.
           ADD C(I) TO I, C(I).
           DISPLAY "B1 " I " " T.
      *    operand is an earlier target (value)
           MOVE 5 TO A. MOVE 1 TO B.
           ADD A TO A, B.
           DISPLAY "B2 " A " " B.
      *    operand is a later target
           MOVE 5 TO A. MOVE 1 TO B.
           ADD A TO B, A.
           DISPLAY "B3 " A " " B.
           STOP RUN.
