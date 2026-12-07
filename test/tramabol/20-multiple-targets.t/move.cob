       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 J PIC 9.
       01 T.
          05 A PIC 9 OCCURS 5.
       01 S PIC X(5).
       PROCEDURE DIVISION.
      *    target subscript after an earlier target is stored
           MOVE "00000" TO T. MOVE 1 TO I.
           MOVE 4 TO I, A(I).
           DISPLAY "M1 " I " " T.
      *    source evaluated once, though a target changes its subscript
           MOVE "52000" TO T. MOVE 1 TO I.
           MOVE A(I) TO I, A(I), J.
           DISPLAY "M2 " I " " J " " T.
      *    source overwritten by the first target
           MOVE "12345" TO T.
           MOVE A(1) TO A(1), J.
           MOVE A(2) TO A(1), J.
           DISPLAY "M3 " J " " T.
      *    refmod after an earlier target is stored
           MOVE "abcde" TO S. MOVE 1 TO I.
           MOVE "3" TO I, S(I:1).
           DISPLAY "M4 " S.
           STOP RUN.
