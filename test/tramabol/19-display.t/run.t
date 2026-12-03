  $ tramabol upon.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 20 };
           record_definition = {
             record: C
             storage: WORKING-STORAGE
             item: {
               qualname: C
               offset: 0
               size: 160
               size-max: 160
               layout: {
                 elementary
                 usage: {
                   display
                   category: ALPHANUMERIC(20)
                 }
               }
             }
           } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 8 };
            record_definition = {
              record: A
              storage: WORKING-STORAGE
              item: {
                qualname: A
                offset: 0
                size: 64
                size-max: 64
                layout: {
                  elementary
                  usage: {
                    display
                    category: ALPHANUMERIC(8)
                  }
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 8 };
            record_definition = {
              record: V
              storage: WORKING-STORAGE
              item: {
                qualname: V
                offset: 0
                size: 64
                size-max: 64
                layout: {
                  elementary
                  usage: {
                    display
                    category: ALPHANUMERIC(8)
                  }
                }
              }
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = "                    ";
             fixed_field_info =
             { field_definition = {
                 qualname: C
                 offset: 0
                 size: 160
                 size-max: 160
                 layout: {
                   elementary
                   usage: {
                     display
                     category: ALPHANUMERIC(20)
                   }
                 }
               }; field_initial_value = None }
             };
           access_ranges = [] };
          { access_field =
            { fixed_field = "        ";
              fixed_field_info =
              { field_definition = {
                  qualname: A
                  offset: 0
                  size: 64
                  size-max: 64
                  layout: {
                    elementary
                    usage: {
                      display
                      category: ALPHANUMERIC(8)
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = "        ";
              fixed_field_info =
              { field_definition = {
                  qualname: V
                  offset: 0
                  size: 64
                  size-max: 64
                  layout: {
                    elementary
                    usage: {
                      display
                      category: ALPHANUMERIC(8)
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] }
          ]
        };
      local_storage = { storage_records = []; storage_fields = [] } };
    module_proc =
    { proc_blocks =
      [|{ block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "to sysout");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "to syserr");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_syserr });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "to console ");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = false; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "and more");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "TRAMABOL_VAR");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true;
                 display_target = Display_upon_environment_name });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "bar");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true;
                 display_target = Display_upon_environment_value })
            |];
          block_term =
          IR_branch {condition = (Cond_exception_raised Display_condition);
            if_true = 2; if_false = 3}
          };
        { block_stmts =
          [|(IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field "        ");
                     field_info =
                     { field_definition = {
                         qualname: V
                         offset: 0
                         size: 64
                         size-max: 64
                         layout: {
                           elementary
                           usage: {
                             display
                             category: ALPHANUMERIC(8)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source =
                 (Accept_environment
                    { data_field = (Constant_field "TRAMABOL_VAR");
                      data_ref_loc = <opaque>; data_refmod = None })
                 });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "[");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "        ");
                       field_info =
                       { field_definition = {
                           qualname: V
                           offset: 0
                           size: 64
                           size-max: 64
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(8)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field "]");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field 2/int32);
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true;
                 display_target = Display_upon_argument_number });
            (IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field "        ");
                     field_info =
                     { field_definition = {
                         qualname: A
                         offset: 0
                         size: 64
                         size-max: 64
                         layout: {
                           elementary
                           usage: {
                             display
                             category: ALPHANUMERIC(8)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source = Accept_argument_value });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "[");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "        ");
                       field_info =
                       { field_definition = {
                           qualname: A
                           offset: 0
                           size: 64
                           size-max: 64
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(8)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field "]");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "x y z");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_command_line });
            (IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {
                     field = (Fixed_field "                    ");
                     field_info =
                     { field_definition = {
                         qualname: C
                         offset: 0
                         size: 160
                         size-max: 160
                         layout: {
                           elementary
                           usage: {
                             display
                             category: ALPHANUMERIC(20)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source = Accept_command_line });
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "[");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {
                       field = (Fixed_field "                    ");
                       field_info =
                       { field_definition = {
                           qualname: C
                           offset: 0
                           size: 160
                           size-max: 160
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(20)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field "]");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = IR_stop {optional_status = None} };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "KO");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = (IR_goto 1) };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "OK");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = (IR_goto 1) }
        |];
      proc_entry = 0 }
    }
  $ tramabol upon.cob a1 b2 c3 2>/dev/null
  to sysout
  to console and more
  OK
  [bar     ]
  [b2      ]
  [x y z               ]
  $ tramabol upon.cob a1 b2 c3 2>&1 >/dev/null
  to syserr
  Terminated with status: 0
  $ tramabol exception.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage = { storage_records = []; storage_fields = [] };
      local_storage = { storage_records = []; storage_fields = [] } };
    module_proc =
    { proc_blocks =
      [|{ block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "bar");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true;
                 display_target = Display_upon_environment_value })
            |];
          block_term =
          IR_branch {condition = (Cond_exception_raised Display_condition);
            if_true = 2; if_false = 3}
          };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "x");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term =
          IR_branch {condition = (Cond_exception_raised Display_condition);
            if_true = 5; if_false = 6}
          };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "no name");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = (IR_goto 1) };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "set");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = (IR_goto 1) };
        { block_stmts = [||]; block_term = IR_stop {optional_status = None} };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "KO");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = (IR_goto 4) };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "OK");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = (IR_goto 4) }
        |];
      proc_entry = 0 }
    }
  $ tramabol exception.cob
  no name
  x
  OK
  Terminated with status: 0
  $ tramabol unsupported.cob
  unsupported.cob:6.11-6.46:
     3          working-storage section.
     4          01 V             PIC X(8).
     5          procedure division.
     6 >            display V "x" upon environment-name
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
     7              display V at 0101
     8              stop run.
  Error: unsupported statement
  unsupported.cob:7.11-7.28:
     4          01 V             PIC X(8).
     5          procedure division.
     6              display V "x" upon environment-name
     7 >            display V at 0101
  ----              ^^^^^^^^^^^^^^^^^
     8              stop run.
  Error: unsupported statement
  [1]
