       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 L PIC 9.
       01 J PIC 9.
       01 S PIC X(6).
       01 R PIC X(6).
       01 G.
          05 G1 PIC 99.
          05 G2 PIC XX.
       01 H.
          05 H1 PIC 99.
          05 H2 PIC XX.
       01 B PIC S9(4).
       01 B2 PIC S9(4).
       01 P PIC S9(5) SIGN LEADING SEPARATE.
       01 P2 PIC S9(5) SIGN LEADING SEPARATE.
       01 N PIC 9(4).
       01 TB.
          05 TA PIC X(2) OCCURS 3.
       01 K PIC 9.
       01 X1.
          05 X2 PIC X(4).
          05 X3 REDEFINES X2 PIC 9(4).
       PROCEDURE DIVISION.
      *    refmod operands changed by earlier targets
           MOVE "abcdef" TO S. MOVE 2 TO I. MOVE 3 TO L.
           MOVE S(I:L) TO I, L, R.
           DISPLAY "N1 " I L " " R.
      *    source overwritten by an earlier target
           MOVE "abcdef" TO S.
           MOVE S(2:3) TO S, R.
           DISPLAY "N2 " S " " R.
      *    group source, overwritten
           MOVE 12 TO G1. MOVE "ab" TO G2.
           MOVE G TO G, H.
           MOVE G TO H, G.
           DISPLAY "N3 " G " " H.
           MOVE "99zz" TO H.
           MOVE G TO G1, H.
           DISPLAY "N4 " G " " H.
      *    binary and packed sources, overwritten
           MOVE -1234 TO B.
           MOVE B TO B, B2, N.
           DISPLAY "N5 " B " " B2 " " N.
           MOVE -567 TO P.
           MOVE P TO P, P2, N.
           DISPLAY "N6 " P " " P2 " " N.
      *    table source, subscript changed by earlier target
           MOVE "112233" TO TB. MOVE 1 TO K.
           MOVE TA(K) TO K, TA(K), R.
           DISPLAY "N7 " K " " TB " " R.
      *    redefined source, overwritten through the alias
           MOVE "1234" TO X2.
           MOVE X3 TO X2, N.
           DISPLAY "N8 " X2 " " N.
           STOP RUN.
