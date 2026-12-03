       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 99     VALUE 7.
       77 X             PIC S99V99 VALUE 10.
       77 Y             PIC S99    VALUE 10.
       77 Q             PIC S99V9.
       77 R             PIC S99.
       77 Z             PIC 9      VALUE 0.
       procedure division.
           divide 4 into X Y
           display X " " Y
           divide 4 into A giving Q R rounded
           display Q " " R
           divide A by 4 giving Q
           display Q
           divide Z into A
             on size error display "size error " A
           end-divide
           divide A by Z giving Q
             on size error display "size error " Q
             not on size error display "KO"
           end-divide
           divide Z into A
           display A
           stop run.
