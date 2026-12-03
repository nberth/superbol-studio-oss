       program-id. prog.
       data division.
       working-storage section.
       77 Q             PIC 99.
       77 Q2            PIC 99.
       77 R             PIC 99.
       procedure division.
           divide 7 by 2 giving Q Q2 remainder R
           stop run.
