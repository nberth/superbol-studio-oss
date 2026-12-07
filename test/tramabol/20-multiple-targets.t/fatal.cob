       IDENTIFICATION DIVISION.
       PROGRAM-ID. FATAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99.
       01 C PIC 9.
       PROCEDURE DIVISION.
           COMPUTE A, C = 42
             ON SIZE ERROR DISPLAY "guarded " A " " C.
           MOVE 0 TO A C.
           ADD 5 TO A, C.
           DISPLAY A " " C.
           COMPUTE A, C = 42.
           DISPLAY A " " C.
           STOP RUN.
