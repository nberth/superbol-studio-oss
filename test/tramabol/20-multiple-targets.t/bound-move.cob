       IDENTIFICATION DIVISION.
       PROGRAM-ID. BMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 T.
          05 A PIC 9 OCCURS 5.
       PROCEDURE DIVISION.
           MOVE 9 TO I, A(I).
           DISPLAY "not reached".
           STOP RUN.
