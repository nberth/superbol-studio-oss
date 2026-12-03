  $ printf 'hello world\n42\nlast' | tramabol input.cob
  [hello] 042
  eof
  [last ]
  eof
  [     ]
  Terminated with status: 0
  $ tramabol dates.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 8 };
           record_definition = {
             record: T
             storage: WORKING-STORAGE
             item: {
               qualname: T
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
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: W
              storage: WORKING-STORAGE
              item: {
                qualname: W
                offset: 0
                size: 8
                size-max: 8
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 1, scale = 0, signed = false)
                  }
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 7 };
            record_definition = {
              record: Y7
              storage: WORKING-STORAGE
              item: {
                qualname: Y7
                offset: 0
                size: 56
                size-max: 56
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 7, scale = 0, signed = false)
                  }
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 5 };
            record_definition = {
              record: Y5
              storage: WORKING-STORAGE
              item: {
                qualname: Y5
                offset: 0
                size: 40
                size-max: 40
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 5, scale = 0, signed = false)
                  }
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 8 };
            record_definition = {
              record: D8
              storage: WORKING-STORAGE
              item: {
                qualname: D8
                offset: 0
                size: 64
                size-max: 64
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 8, scale = 0, signed = false)
                  }
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 6 };
            record_definition = {
              record: D6
              storage: WORKING-STORAGE
              item: {
                qualname: D6
                offset: 0
                size: 48
                size-max: 48
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 6, scale = 0, signed = false)
                  }
                }
              }
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = "        ";
             fixed_field_info =
             { field_definition = {
                 qualname: T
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
            { fixed_field = " ";
              fixed_field_info =
              { field_definition = {
                  qualname: W
                  offset: 0
                  size: 8
                  size-max: 8
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 1, scale = 0, signed = false)
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = "       ";
              fixed_field_info =
              { field_definition = {
                  qualname: Y7
                  offset: 0
                  size: 56
                  size-max: 56
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 7, scale = 0, signed = false)
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = "     ";
              fixed_field_info =
              { field_definition = {
                  qualname: Y5
                  offset: 0
                  size: 40
                  size-max: 40
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 5, scale = 0, signed = false)
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = "        ";
              fixed_field_info =
              { field_definition = {
                  qualname: D8
                  offset: 0
                  size: 64
                  size-max: 64
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 8, scale = 0, signed = false)
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = "      ";
              fixed_field_info =
              { field_definition = {
                  qualname: D6
                  offset: 0
                  size: 48
                  size-max: 48
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 6, scale = 0, signed = false)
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
          [|(IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field "      ");
                     field_info =
                     { field_definition = {
                         qualname: D6
                         offset: 0
                         size: 48
                         size-max: 48
                         layout: {
                           elementary
                           usage: {
                             display
                             category:
                              NUMERIC(digits = 6, scale = 0, signed = false)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source = Accept_date });
            (IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field "        ");
                     field_info =
                     { field_definition = {
                         qualname: D8
                         offset: 0
                         size: 64
                         size-max: 64
                         layout: {
                           elementary
                           usage: {
                             display
                             category:
                              NUMERIC(digits = 8, scale = 0, signed = false)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source = Accept_date_yyyymmdd });
            (IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field "     ");
                     field_info =
                     { field_definition = {
                         qualname: Y5
                         offset: 0
                         size: 40
                         size-max: 40
                         layout: {
                           elementary
                           usage: {
                             display
                             category:
                              NUMERIC(digits = 5, scale = 0, signed = false)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source = Accept_day });
            (IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field "       ");
                     field_info =
                     { field_definition = {
                         qualname: Y7
                         offset: 0
                         size: 56
                         size-max: 56
                         layout: {
                           elementary
                           usage: {
                             display
                             category:
                              NUMERIC(digits = 7, scale = 0, signed = false)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source = Accept_day_yyyyddd });
            (IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field " ");
                     field_info =
                     { field_definition = {
                         qualname: W
                         offset: 0
                         size: 8
                         size-max: 8
                         layout: {
                           elementary
                           usage: {
                             display
                             category:
                              NUMERIC(digits = 1, scale = 0, signed = false)
                           }
                         }
                       }; field_initial_value = None }};
                   data_ref_loc = <opaque>; data_refmod = None };
                 accept_source = Accept_day_of_week });
            (IR_accept
               { accept_target =
                 { data_field =
                   Field_in_memory {field = (Fixed_field "        ");
                     field_info =
                     { field_definition = {
                         qualname: T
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
                 accept_source = Accept_time });
            IR_move {
              source =
              { data_field =
                Field_in_memory {field = (Fixed_field "        ");
                  field_info =
                  { field_definition = {
                      qualname: T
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
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref = (Constant_field 1/int32);
                          field_ref_loc = <opaque> };
                        refmod_length =
                        (Some { field_ref = (Constant_field 6/int32);
                                field_ref_loc = <opaque> })
                        })
                };
              targets =
              [{ data_field =
                 Field_in_memory {field = (Fixed_field "        ");
                   field_info =
                   { field_definition = {
                       qualname: T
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
                 data_ref_loc = <opaque>; data_refmod = None }]};
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: D6
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 6, scale = 0, signed = false)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field " ");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "        ");
                       field_info =
                       { field_definition = {
                           qualname: D8
                           offset: 0
                           size: 64
                           size-max: 64
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 8, scale = 0, signed = false)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field " ");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "     ");
                       field_info =
                       { field_definition = {
                           qualname: Y5
                           offset: 0
                           size: 40
                           size-max: 40
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 5, scale = 0, signed = false)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field " ");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "       ");
                       field_info =
                       { field_definition = {
                           qualname: Y7
                           offset: 0
                           size: 56
                           size-max: 56
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 7, scale = 0, signed = false)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field " ");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: W
                           offset: 0
                           size: 8
                           size-max: 8
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 1, scale = 0, signed = false)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field " ");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "        ");
                       field_info =
                       { field_definition = {
                           qualname: T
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
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = IR_stop {optional_status = None} }
        |];
      proc_entry = 0 }
    }
  $ COB_CURRENT_DATE="2026/12/03 10:20:30" tramabol dates.cob
  261203 20261203 26337 2026337 4 102030  
  Terminated with status: 0
  $ TRAMABOL_TEST_VAR=foo tramabol env.cob a1 b2
  set
  [foo     ]
  unset
  [a1 b2               ]
  [a1      ]
  [b2      ]
  no more arguments
  Terminated with status: 0
  $ tramabol unsupported.cob
  unsupported.cob:6.11-6.32:
     3          working-storage section.
     4          01 N             PIC 9(3).
     5          procedure division.
     6 >            accept N from columns
  ----              ^^^^^^^^^^^^^^^^^^^^^
     7              stop run.
  Error: unsupported statement
  [1]
