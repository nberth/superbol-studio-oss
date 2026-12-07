       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNAPSHOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 L PIC 9 VALUE 3.
       01 S PIC X(6) VALUE "abcdef".
       01 R PIC X(6).
       PROCEDURE DIVISION.
      *    the source and its refmod operands are taken before any
      *    target is stored
           MOVE S(I:L) TO I, L, R.
           DISPLAY I L " " R.
           STOP RUN.
