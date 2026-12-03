  $ tramabol string.cob
  [abc-12|.........]
  [..abc def 12,34.] 16
  overflow
  [abc def abc def ]
  no overflow
  [xy..............]
  bad pointer
  [xy..............] 20
  ab ab!   
  Terminated with status: 0
  $ tramabol unstring.cob
  [ab  |cd  |    ]
  [ab  |cd  |ef  ] [, |; ] 02 02
  [cd  |    |ef,,] 15 03
  overflow
  [ab,c|d;;e]
  no overflow
  0012 [34  ]
  Terminated with status: 0
