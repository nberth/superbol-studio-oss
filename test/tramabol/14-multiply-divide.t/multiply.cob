       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 99     VALUE 7.
       77 B             PIC S99V9  VALUE -2.5.
       77 X             PIC S999V9 VALUE 3.
       77 Y             PIC S99    VALUE 4.
       77 R             PIC S99.
       procedure division.
           multiply A by X Y
           display X " " Y
           multiply B by X
           display X
           multiply A by B giving X R rounded
           display X " " R
           multiply 15 by A
             on size error display "size error " A
           end-multiply
           multiply 2 by A
             not on size error display "no size error " A
           end-multiply
           multiply 15 by A
           display A
           stop run.
