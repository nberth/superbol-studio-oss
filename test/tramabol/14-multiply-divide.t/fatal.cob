       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 99     VALUE 60.
       77 X             PIC 99     VALUE 11.
       77 Z             PIC 9      VALUE 0.
       procedure division.
           add A to X
             on size error display "guarded " X
           end-add
           compute X = A * 2
             on size error display "guarded " X
           end-compute
           divide Z into A
             on size error display "guarded " A
           end-divide
           display "unguarded"
           add 1 to X
           display X
           compute X = A * 2
           display X
           stop run.
