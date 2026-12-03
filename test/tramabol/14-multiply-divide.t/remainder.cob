       program-id. prog.
       data division.
       working-storage section.
       77 A             PIC 99     VALUE 7.
       77 Q             PIC 99.
       77 R             PIC 99.
       procedure division.
           divide A by 2 giving Q remainder R
           stop run.
