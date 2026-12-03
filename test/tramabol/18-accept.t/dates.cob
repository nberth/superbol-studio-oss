       program-id. prog.
       data division.
       working-storage section.
       01 D6            PIC 9(6).
       01 D8            PIC 9(8).
       01 Y5            PIC 9(5).
       01 Y7            PIC 9(7).
       01 W             PIC 9.
       01 T             PIC X(8).
       procedure division.
           accept D6 from date
           accept D8 from date yyyymmdd
           accept Y5 from day
           accept Y7 from day yyyyddd
           accept W from day-of-week
           accept T from time
           move T (1:6) to T
           display D6 " " D8 " " Y5 " " Y7 " " W " " T
           stop run.
