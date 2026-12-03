       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC S99    VALUE 7.
       77 B             PIC 99V9   VALUE 17.5.
       77 Q             PIC S99.
       77 R             PIC S9V9.
       77 S             PIC 9.
       77 Z             PIC 9      VALUE 0.
       01 T.
          02 E          PIC 9      OCCURS 9.
       procedure division.
           divide A by 2 giving Q remainder R
           display Q " " R
           divide 4 into B giving Q remainder R
           display Q " " R
           divide A by 2 giving Q rounded remainder R
           display Q " " R
           divide -7 by 2 giving Q remainder R
           display Q " " R
           move all "0" to T
           divide 23 by 4 giving S remainder E (S)
           display S " " T
           divide 100 by 3 giving S remainder R
             on size error display "size error " S " " R
           end-divide
           divide A by Z giving Q remainder R
             on size error display "size error " Q " " R
             not on size error display "KO"
           end-divide
           divide A by Z giving Q remainder R
           display Q " " R
           stop run.
