       IDENTIFICATION DIVISION.
       PROGRAM-ID. BCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 T.
          05 A PIC 9 OCCURS 5.
       PROCEDURE DIVISION.
           COMPUTE I, A(I) = 9.
           DISPLAY "not reached".
           STOP RUN.
