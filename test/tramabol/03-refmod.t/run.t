  $ tramabol prog.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 1 };
           record_definition = {
             record: TWO
             storage: WORKING-STORAGE
             item: {
               qualname: TWO
               offset: 0
               size: 8
               size-max: 8
               layout: {
                 elementary
                 usage: {
                   display
                   category: NUMERIC(digits = 1, scale = 0, signed = false)
                 }
                 value: 2
               }
             }
           } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: ONE
              storage: WORKING-STORAGE
              item: {
                qualname: ONE
                offset: 0
                size: 8
                size-max: 8
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 1, scale = 0, signed = false)
                  }
                  value: 1
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: ZER
              storage: WORKING-STORAGE
              item: {
                qualname: ZER
                offset: 0
                size: 8
                size-max: 8
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 1, scale = 0, signed = false)
                  }
                  value: 0
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 3 };
            record_definition = {
              record: Y
              storage: WORKING-STORAGE
              item: {
                qualname: Y
                offset: 0
                size: 24
                size-max: 24
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 3, scale = 0, signed = false)
                  }
                  value: 123
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 6 };
            record_definition = {
              record: X
              storage: WORKING-STORAGE
              item: {
                qualname: X
                offset: 0
                size: 48
                size-max: 48
                layout: {
                  elementary
                  usage: {
                    display
                    category: ALPHANUMERIC(6)
                  }
                  value: "ABCDEF"
                }
              }
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = " ";
             fixed_field_info =
             { field_definition = {
                 qualname: TWO
                 offset: 0
                 size: 8
                 size-max: 8
                 layout: {
                   elementary
                   usage: {
                     display
                     category: NUMERIC(digits = 1, scale = 0, signed = false)
                   }
                   value: 2
                 }
               }; field_initial_value = (Some 2/int32) }
             };
           access_ranges = [] };
          { access_field =
            { fixed_field = " ";
              fixed_field_info =
              { field_definition = {
                  qualname: ONE
                  offset: 0
                  size: 8
                  size-max: 8
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 1, scale = 0, signed = false)
                    }
                    value: 1
                  }
                }; field_initial_value = (Some 1/int32) }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = " ";
              fixed_field_info =
              { field_definition = {
                  qualname: ZER
                  offset: 0
                  size: 8
                  size-max: 8
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 1, scale = 0, signed = false)
                    }
                    value: 0
                  }
                }; field_initial_value = (Some 0/int32) }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = "   ";
              fixed_field_info =
              { field_definition = {
                  qualname: Y
                  offset: 0
                  size: 24
                  size-max: 24
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 3, scale = 0, signed = false)
                    }
                    value: 123
                  }
                }; field_initial_value = (Some 123/int32) }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = "      ";
              fixed_field_info =
              { field_definition = {
                  qualname: X
                  offset: 0
                  size: 48
                  size-max: 48
                  layout: {
                    elementary
                    usage: {
                      display
                      category: ALPHANUMERIC(6)
                    }
                    value: "ABCDEF"
                  }
                }; field_initial_value = (Some "ABCDEF") }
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
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 1/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref = (Constant_field 2/int32);
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 3/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref = (Constant_field 1/int32);
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 4/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref = (Constant_field 3/int32);
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 6/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref = (Constant_field 1/int32);
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term =
          IR_branch {
            condition =
            Cond_compare {
              left =
              { field_ref =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: ONE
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
                        value: 1
                      }
                    }; field_initial_value = (Some 1/int32) }};
                field_ref_loc = <opaque> };
              relation = Less;
              right =
              { field_ref = (Constant_field 1/int32); field_ref_loc = <opaque>
                }};
            if_true = 1; if_false = 2}
          };
        { block_stmts = [||];
          block_term =
          (IR_fatal
             Refmod_length_exception {
               offset =
               { field_ref = (Constant_field 6/int32); field_ref_loc = <opaque>
                 };
               length =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: ONE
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
                         value: 1
                       }
                     }; field_initial_value = (Some 1/int32) }};
                 field_ref_loc = <opaque> };
               size = 6})
          };
        { block_stmts = [||];
          block_term =
          IR_branch {
            condition =
            Cond_numeric_compare {
              left =
              Arith_binop {
                left =
                (Arith_operand
                   { field_ref = (Constant_field 6/int32);
                     field_ref_loc = <opaque> });
                operator = Sum;
                right =
                (Arith_operand
                   { field_ref =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: ONE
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
                             value: 1
                           }
                         }; field_initial_value = (Some 1/int32) }};
                     field_ref_loc = <opaque> });
                loc = <opaque>};
              relation = Greater;
              right =
              (Arith_operand
                 { field_ref = (Constant_field 7/int32);
                   field_ref_loc = <opaque> })};
            if_true = 1; if_false = 3}
          };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 6/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref =
                                     Field_in_memory {
                                       field = (Fixed_field " ");
                                       field_info =
                                       { field_definition = {
                                           qualname: ONE
                                           offset: 0
                                           size: 8
                                           size-max: 8
                                           layout: {
                                             elementary
                                             usage: {
                                               display
                                               category:
                                                NUMERIC(digits = 1, scale = 0,
                                                        signed = false)
                                             }
                                             value: 1
                                           }
                                         };
                                         field_initial_value = (Some 1/int32) }};
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 1/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 3/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 4/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 6/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term =
          IR_branch {
            condition =
            Cond_compare {
              left =
              { field_ref =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: ONE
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
                        value: 1
                      }
                    }; field_initial_value = (Some 1/int32) }};
                field_ref_loc = <opaque> };
              relation = Less;
              right =
              { field_ref = (Constant_field 1/int32); field_ref_loc = <opaque>
                }};
            if_true = 4; if_false = 5}
          };
        { block_stmts = [||];
          block_term =
          (IR_fatal
             Refmod_offset_exception {
               offset =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: ONE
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
                         value: 1
                       }
                     }; field_initial_value = (Some 1/int32) }};
                 field_ref_loc = <opaque> };
               size = 6})
          };
        { block_stmts = [||];
          block_term =
          IR_branch {
            condition =
            Cond_compare {
              left =
              { field_ref =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: ONE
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
                        value: 1
                      }
                    }; field_initial_value = (Some 1/int32) }};
                field_ref_loc = <opaque> };
              relation = Greater;
              right =
              { field_ref = (Constant_field 6/int32); field_ref_loc = <opaque>
                }};
            if_true = 4; if_false = 6}
          };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "ABCDEF"
                           }
                         }; field_initial_value = (Some "ABCDEF") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref =
                               Field_in_memory {field = (Fixed_field " ");
                                 field_info =
                                 { field_definition = {
                                     qualname: ONE
                                     offset: 0
                                     size: 8
                                     size-max: 8
                                     layout: {
                                       elementary
                                       usage: {
                                         display
                                         category:
                                          NUMERIC(digits = 1, scale = 0,
                                                  signed = false)
                                       }
                                       value: 1
                                     }
                                   }; field_initial_value = (Some 1/int32) }};
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "   ");
                       field_info =
                       { field_definition = {
                           qualname: Y
                           offset: 0
                           size: 24
                           size-max: 24
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 3, scale = 0, signed = false)
                             }
                             value: 123
                           }
                         }; field_initial_value = (Some 123/int32) }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 1/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref = (Constant_field 3/int32);
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "   ");
                       field_info =
                       { field_definition = {
                           qualname: Y
                           offset: 0
                           size: 24
                           size-max: 24
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 3, scale = 0, signed = false)
                             }
                             value: 123
                           }
                         }; field_initial_value = (Some 123/int32) }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 2/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref = (Constant_field 2/int32);
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "   ");
                       field_info =
                       { field_definition = {
                           qualname: Y
                           offset: 0
                           size: 24
                           size-max: 24
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 3, scale = 0, signed = false)
                             }
                             value: 123
                           }
                         }; field_initial_value = (Some 123/int32) }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 3/int32);
                               field_ref_loc = <opaque> };
                             refmod_length =
                             (Some { field_ref = (Constant_field 1/int32);
                                     field_ref_loc = <opaque> })
                             })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "   ");
                       field_info =
                       { field_definition = {
                           qualname: Y
                           offset: 0
                           size: 24
                           size-max: 24
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 3, scale = 0, signed = false)
                             }
                             value: 123
                           }
                         }; field_initial_value = (Some 123/int32) }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 1/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "   ");
                       field_info =
                       { field_definition = {
                           qualname: Y
                           offset: 0
                           size: 24
                           size-max: 24
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 3, scale = 0, signed = false)
                             }
                             value: 123
                           }
                         }; field_initial_value = (Some 123/int32) }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 2/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "   ");
                       field_info =
                       { field_definition = {
                           qualname: Y
                           offset: 0
                           size: 24
                           size-max: 24
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 3, scale = 0, signed = false)
                             }
                             value: 123
                           }
                         }; field_initial_value = (Some 123/int32) }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 3/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = IR_stop {optional_status = None} }
        |];
      proc_entry = 0 }
    }

  $ tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  Terminated with status: 0

  $ ERROR=0 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:28.24-28.25:
    25              display Y (2:)
    26              display Y (3:)
    27          >>IF   ERROR = 0
    28 >            display X (4:4)
  ----                           ^
    29          >>ELIF ERROR = 1
    30              display X (6:2)
  Error: Invalid length in reference modification: got 4, expected in
         [1..3] when given offset is 4
  [1]

  $ ERROR=1 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:30.24-30.25:
    27          >>IF   ERROR = 0
    28              display X (4:4)
    29          >>ELIF ERROR = 1
    30 >            display X (6:2)
  ----                           ^
    31          >>ELIF ERROR = 2
    32              display X (6:TWO)
  Error: Invalid length in reference modification: got 2, expected in
         [1..1] when given offset is 6
  [1]

  $ ERROR=2 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:32.24-32.27:
    29          >>ELIF ERROR = 1
    30              display X (6:2)
    31          >>ELIF ERROR = 2
    32 >            display X (6:TWO)
  ----                           ^^^
    33          >>ELIF ERROR = 3
    34              display X (-1:1)
  Error: Invalid length in reference modification: got 2, expected in
         [1..1] when given offset is 6
  [1]

  $ ERROR=3 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:34.22-34.24:
    31          >>ELIF ERROR = 2
    32              display X (6:TWO)
    33          >>ELIF ERROR = 3
    34 >            display X (-1:1)
  ----                         ^^
    35          >>ELIF ERROR = 4
    36              display Y (4:1)
  Error: Invalid offset in reference modification: got -1, expected in [1..6]
  [1]

  $ ERROR=4 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:36.22-36.23:
    33          >>ELIF ERROR = 3
    34              display X (-1:1)
    35          >>ELIF ERROR = 4
    36 >            display Y (4:1)
  ----                         ^
    37          >>ELIF ERROR = 5
    38              display Y (0:1)
  Error: Invalid offset in reference modification: got 4, expected in [1..3]
  [1]

  $ ERROR=5 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:38.22-38.23:
    35          >>ELIF ERROR = 4
    36              display Y (4:1)
    37          >>ELIF ERROR = 5
    38 >            display Y (0:1)
  ----                         ^
    39          >>ELIF ERROR = 6
    40              display Y (ZER:1)
  Error: Invalid offset in reference modification: got 0, expected in [1..3]
  [1]

  $ ERROR=6 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:40.22-40.25:
    37          >>ELIF ERROR = 5
    38              display Y (0:1)
    39          >>ELIF ERROR = 6
    40 >            display Y (ZER:1)
  ----                         ^^^
    41          >>ELIF ERROR = 7
    42              display X (7:)
  Error: Invalid offset in reference modification: got 0, expected in [1..3]
  [1]
  $ ERROR=7 tramabol prog.cob
  AB
  C
  DEF
  F
  F
  ABCDEF
  CDEF
  DEF
  F
  ABCDEF
  123
  23
  3
  123
  23
  3
  prog.cob:42.22-42.23:
    39          >>ELIF ERROR = 6
    40              display Y (ZER:1)
    41          >>ELIF ERROR = 7
    42 >            display X (7:)
  ----                         ^
    43          >>END-IF
    44              stop run.
  Error: Invalid offset in reference modification: got 7, expected in [1..6]
  [1]
  $ tramabol variables.cob
  BC  
  variables.cob:12.21-12.22:
     9              move X (I:L) to Y
    10              display Y
    11              move 4 to L
    12 >            move X (I:L) to Y
  ----                        ^
    13              display Y
    14              stop run.
  Error: Invalid length in reference modification: got 4, expected in
         [1..3] when given offset is 2
  [1]
  $ tramabol constant.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 3 };
           record_definition = {
             record: Y
             storage: WORKING-STORAGE
             item: {
               qualname: Y
               offset: 0
               size: 24
               size-max: 24
               layout: {
                 elementary
                 usage: {
                   display
                   category: ALPHANUMERIC(3)
                 }
               }
             }
           } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 6 };
            record_definition = {
              record: X
              storage: WORKING-STORAGE
              item: {
                qualname: X
                offset: 0
                size: 48
                size-max: 48
                layout: {
                  elementary
                  usage: {
                    display
                    category: ALPHANUMERIC(6)
                  }
                  value: "abcdef"
                }
              }
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = "   ";
             fixed_field_info =
             { field_definition = {
                 qualname: Y
                 offset: 0
                 size: 24
                 size-max: 24
                 layout: {
                   elementary
                   usage: {
                     display
                     category: ALPHANUMERIC(3)
                   }
                 }
               }; field_initial_value = None }
             };
           access_ranges = [] };
          { access_field =
            { fixed_field = "      ";
              fixed_field_info =
              { field_definition = {
                  qualname: X
                  offset: 0
                  size: 48
                  size-max: 48
                  layout: {
                    elementary
                    usage: {
                      display
                      category: ALPHANUMERIC(6)
                    }
                    value: "abcdef"
                  }
                }; field_initial_value = (Some "abcdef") }
              };
            access_ranges = [] }
          ]
        };
      local_storage = { storage_records = []; storage_fields = [] } };
    module_proc =
    { proc_blocks =
      [|{ block_stmts =
          [|IR_move {
              source =
              { data_field =
                Field_in_memory {field = (Fixed_field "      ");
                  field_info =
                  { field_definition = {
                      qualname: X
                      offset: 0
                      size: 48
                      size-max: 48
                      layout: {
                        elementary
                        usage: {
                          display
                          category: ALPHANUMERIC(6)
                        }
                        value: "abcdef"
                      }
                    }; field_initial_value = (Some "abcdef") }};
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref = (Constant_field 2/int32);
                          field_ref_loc = <opaque> };
                        refmod_length =
                        (Some { field_ref = (Constant_field 3/int32);
                                field_ref_loc = <opaque> })
                        })
                };
              targets =
              [{ data_field =
                 Field_in_memory {field = (Fixed_field "   ");
                   field_info =
                   { field_definition = {
                       qualname: Y
                       offset: 0
                       size: 24
                       size-max: 24
                       layout: {
                         elementary
                         usage: {
                           display
                           category: ALPHANUMERIC(3)
                         }
                       }
                     }; field_initial_value = None }};
                 data_ref_loc = <opaque>; data_refmod = None }]};
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "   ");
                       field_info =
                       { field_definition = {
                           qualname: Y
                           offset: 0
                           size: 24
                           size-max: 24
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(3)
                             }
                           }
                         }; field_initial_value = None }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: X
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
                             }
                             value: "abcdef"
                           }
                         }; field_initial_value = (Some "abcdef") }};
                     data_ref_loc = <opaque>;
                     data_refmod =
                     (Some { refmod_left =
                             { field_ref = (Constant_field 5/int32);
                               field_ref_loc = <opaque> };
                             refmod_length = None })
                     }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = IR_stop {optional_status = None} }
        |];
      proc_entry = 0 }
    }
  $ tramabol constant.cob
  bcdef
  Terminated with status: 0
