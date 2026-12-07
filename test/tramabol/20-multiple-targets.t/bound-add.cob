       IDENTIFICATION DIVISION.
       PROGRAM-ID. BADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 T.
          05 A PIC 9 OCCURS 5.
       PROCEDURE DIVISION.
           ADD 8 TO I, A(I).
           DISPLAY "not reached".
           STOP RUN.
