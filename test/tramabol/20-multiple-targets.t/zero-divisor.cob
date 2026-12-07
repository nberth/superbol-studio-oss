       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZDIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 T.
          05 E PIC 9 OCCURS 5.
       PROCEDURE DIVISION.
      *    the first target makes the divisor of the second zero
           MOVE 4 TO I. MOVE "10020" TO T.
           DIVIDE E(I) INTO I, E(I).
           DISPLAY "Z1 " I " " T.
           STOP RUN.
