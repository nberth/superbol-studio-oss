Moves with several targets; the outputs are the ones of cobc 3.3 and 4.0.

  $ tramabol move.cob
  M1 4 00040
  M2 5 5 52005
  M3 2 22345
  M4 ab3de
  Terminated with status: 0
  $ tramabol aliasing.cob
  N1 00 bcd   
  N2 bcd    bcd   
  N3 12ab 12ab
  N4 12ab 12ab
  N5 -1234 -1234 1234
  N6 -00567 -00567 0567
  N7 1 112233 11    
  N8 1234 1234
  Terminated with status: 0
  $ tramabol snapshot.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 6 };
           record_definition = {
             record: R
             storage: WORKING-STORAGE
             item: {
               qualname: R
               offset: 0
               size: 48
               size-max: 48
               layout: {
                 elementary
                 usage: {
                   display
                   category: ALPHANUMERIC(6)
                 }
               }
             }
           } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 6 };
            record_definition = {
              record: S
              storage: WORKING-STORAGE
              item: {
                qualname: S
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
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: L
              storage: WORKING-STORAGE
              item: {
                qualname: L
                offset: 0
                size: 8
                size-max: 8
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 1, scale = 0, signed = false)
                  }
                  value: 3
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: I
              storage: WORKING-STORAGE
              item: {
                qualname: I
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
            { Types.record_data_ptr = <opaque>; record_data_size = 6 };
            record_definition = {
              record: -TMP-1
              storage: WORKING-STORAGE
              item: {
                qualname: -TMP-1
                offset: 0
                size: 48
                size-max: 48
                layout: {
                  elementary
                  usage: {
                    display
                    category: ALPHANUMERIC(6)
                  }
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: -TMP-2
              storage: WORKING-STORAGE
              item: {
                qualname: -TMP-2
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
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: -TMP-3
              storage: WORKING-STORAGE
              item: {
                qualname: -TMP-3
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
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = "      ";
             fixed_field_info =
             { field_definition = {
                 qualname: R
                 offset: 0
                 size: 48
                 size-max: 48
                 layout: {
                   elementary
                   usage: {
                     display
                     category: ALPHANUMERIC(6)
                   }
                 }
               }; field_initial_value = None }
             };
           access_ranges = [] };
          { access_field =
            { fixed_field = "      ";
              fixed_field_info =
              { field_definition = {
                  qualname: S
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
            access_ranges = [] };
          { access_field =
            { fixed_field = " ";
              fixed_field_info =
              { field_definition = {
                  qualname: L
                  offset: 0
                  size: 8
                  size-max: 8
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 1, scale = 0, signed = false)
                    }
                    value: 3
                  }
                }; field_initial_value = (Some 3/int32) }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = " ";
              fixed_field_info =
              { field_definition = {
                  qualname: I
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
                      qualname: S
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
                data_ref_loc = <opaque>; data_refmod = None };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field "      ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
                      offset: 0
                      size: 48
                      size-max: 48
                      layout: {
                        elementary
                        usage: {
                          display
                          category: ALPHANUMERIC(6)
                        }
                      }
                    }; field_initial_value = None }};
                data_ref_loc = <opaque>; data_refmod = None }};
            IR_move {
              source =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: I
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
                        value: 2
                      }
                    }; field_initial_value = (Some 2/int32) }};
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref = (Constant_field 1/int32);
                          field_ref_loc = <opaque> };
                        refmod_length = None })
                };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-2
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
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref = (Constant_field 1/int32);
                          field_ref_loc = <opaque> };
                        refmod_length = None })
                }};
            IR_move {
              source =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: L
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
                        value: 3
                      }
                    }; field_initial_value = (Some 3/int32) }};
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref = (Constant_field 1/int32);
                          field_ref_loc = <opaque> };
                        refmod_length = None })
                };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-3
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
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref = (Constant_field 1/int32);
                          field_ref_loc = <opaque> };
                        refmod_length = None })
                }}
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
                      qualname: -TMP-2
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
             Refmod_offset_exception {
               offset =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: -TMP-2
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
                      qualname: -TMP-2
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
                field_ref_loc = <opaque> };
              relation = Greater;
              right =
              { field_ref = (Constant_field 6/int32); field_ref_loc = <opaque>
                }};
            if_true = 1; if_false = 3}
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
                      qualname: -TMP-3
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
             Refmod_length_exception {
               offset =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: -TMP-2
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
                 field_ref_loc = <opaque> };
               length =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: -TMP-3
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
                   { field_ref =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: -TMP-2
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
                     field_ref_loc = <opaque> });
                operator = Sum;
                right =
                (Arith_operand
                   { field_ref =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: -TMP-3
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
                     field_ref_loc = <opaque> });
                loc = <opaque>};
              relation = Greater;
              right =
              (Arith_operand
                 { field_ref = (Constant_field 7/int32);
                   field_ref_loc = <opaque> })};
            if_true = 4; if_false = 6}
          };
        { block_stmts =
          [|IR_move {
              source =
              { data_field =
                Field_in_memory {field = (Fixed_field "      ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
                      offset: 0
                      size: 48
                      size-max: 48
                      layout: {
                        elementary
                        usage: {
                          display
                          category: ALPHANUMERIC(6)
                        }
                      }
                    }; field_initial_value = None }};
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref =
                          Field_in_memory {field = (Fixed_field " ");
                            field_info =
                            { field_definition = {
                                qualname: -TMP-2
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
                                }
                              }; field_initial_value = None }};
                          field_ref_loc = <opaque> };
                        refmod_length =
                        (Some { field_ref =
                                Field_in_memory {field = (Fixed_field " ");
                                  field_info =
                                  { field_definition = {
                                      qualname: -TMP-3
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
                                      }
                                    }; field_initial_value = None }};
                                field_ref_loc = <opaque> })
                        })
                };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: I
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
                        value: 2
                      }
                    }; field_initial_value = (Some 2/int32) }};
                data_ref_loc = <opaque>; data_refmod = None }}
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
                      qualname: -TMP-2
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
                field_ref_loc = <opaque> };
              relation = Less;
              right =
              { field_ref = (Constant_field 1/int32); field_ref_loc = <opaque>
                }};
            if_true = 7; if_false = 8}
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
                       qualname: -TMP-2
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
                      qualname: -TMP-2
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
                field_ref_loc = <opaque> };
              relation = Greater;
              right =
              { field_ref = (Constant_field 6/int32); field_ref_loc = <opaque>
                }};
            if_true = 7; if_false = 9}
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
                      qualname: -TMP-3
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
                field_ref_loc = <opaque> };
              relation = Less;
              right =
              { field_ref = (Constant_field 1/int32); field_ref_loc = <opaque>
                }};
            if_true = 10; if_false = 11}
          };
        { block_stmts = [||];
          block_term =
          (IR_fatal
             Refmod_length_exception {
               offset =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: -TMP-2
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
                 field_ref_loc = <opaque> };
               length =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: -TMP-3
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
                   { field_ref =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: -TMP-2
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
                     field_ref_loc = <opaque> });
                operator = Sum;
                right =
                (Arith_operand
                   { field_ref =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: -TMP-3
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
                     field_ref_loc = <opaque> });
                loc = <opaque>};
              relation = Greater;
              right =
              (Arith_operand
                 { field_ref = (Constant_field 7/int32);
                   field_ref_loc = <opaque> })};
            if_true = 10; if_false = 12}
          };
        { block_stmts =
          [|IR_move {
              source =
              { data_field =
                Field_in_memory {field = (Fixed_field "      ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
                      offset: 0
                      size: 48
                      size-max: 48
                      layout: {
                        elementary
                        usage: {
                          display
                          category: ALPHANUMERIC(6)
                        }
                      }
                    }; field_initial_value = None }};
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref =
                          Field_in_memory {field = (Fixed_field " ");
                            field_info =
                            { field_definition = {
                                qualname: -TMP-2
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
                                }
                              }; field_initial_value = None }};
                          field_ref_loc = <opaque> };
                        refmod_length =
                        (Some { field_ref =
                                Field_in_memory {field = (Fixed_field " ");
                                  field_info =
                                  { field_definition = {
                                      qualname: -TMP-3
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
                                      }
                                    }; field_initial_value = None }};
                                field_ref_loc = <opaque> })
                        })
                };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: L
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
                        value: 3
                      }
                    }; field_initial_value = (Some 3/int32) }};
                data_ref_loc = <opaque>; data_refmod = None }}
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
                      qualname: -TMP-2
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
                field_ref_loc = <opaque> };
              relation = Less;
              right =
              { field_ref = (Constant_field 1/int32); field_ref_loc = <opaque>
                }};
            if_true = 13; if_false = 14}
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
                       qualname: -TMP-2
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
                      qualname: -TMP-2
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
                field_ref_loc = <opaque> };
              relation = Greater;
              right =
              { field_ref = (Constant_field 6/int32); field_ref_loc = <opaque>
                }};
            if_true = 13; if_false = 15}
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
                      qualname: -TMP-3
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
                field_ref_loc = <opaque> };
              relation = Less;
              right =
              { field_ref = (Constant_field 1/int32); field_ref_loc = <opaque>
                }};
            if_true = 16; if_false = 17}
          };
        { block_stmts = [||];
          block_term =
          (IR_fatal
             Refmod_length_exception {
               offset =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: -TMP-2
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
                 field_ref_loc = <opaque> };
               length =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: -TMP-3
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
                   { field_ref =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: -TMP-2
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
                     field_ref_loc = <opaque> });
                operator = Sum;
                right =
                (Arith_operand
                   { field_ref =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: -TMP-3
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
                     field_ref_loc = <opaque> });
                loc = <opaque>};
              relation = Greater;
              right =
              (Arith_operand
                 { field_ref = (Constant_field 7/int32);
                   field_ref_loc = <opaque> })};
            if_true = 16; if_false = 18}
          };
        { block_stmts =
          [|IR_move {
              source =
              { data_field =
                Field_in_memory {field = (Fixed_field "      ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
                      offset: 0
                      size: 48
                      size-max: 48
                      layout: {
                        elementary
                        usage: {
                          display
                          category: ALPHANUMERIC(6)
                        }
                      }
                    }; field_initial_value = None }};
                data_ref_loc = <opaque>;
                data_refmod =
                (Some { refmod_left =
                        { field_ref =
                          Field_in_memory {field = (Fixed_field " ");
                            field_info =
                            { field_definition = {
                                qualname: -TMP-2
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
                                }
                              }; field_initial_value = None }};
                          field_ref_loc = <opaque> };
                        refmod_length =
                        (Some { field_ref =
                                Field_in_memory {field = (Fixed_field " ");
                                  field_info =
                                  { field_definition = {
                                      qualname: -TMP-3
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
                                      }
                                    }; field_initial_value = None }};
                                field_ref_loc = <opaque> })
                        })
                };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field "      ");
                  field_info =
                  { field_definition = {
                      qualname: R
                      offset: 0
                      size: 48
                      size-max: 48
                      layout: {
                        elementary
                        usage: {
                          display
                          category: ALPHANUMERIC(6)
                        }
                      }
                    }; field_initial_value = None }};
                data_ref_loc = <opaque>; data_refmod = None }};
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: I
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
                             value: 2
                           }
                         }; field_initial_value = (Some 2/int32) }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field " ");
                       field_info =
                       { field_definition = {
                           qualname: L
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
                             value: 3
                           }
                         }; field_initial_value = (Some 3/int32) }};
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field = (Constant_field " ");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "      ");
                       field_info =
                       { field_definition = {
                           qualname: R
                           offset: 0
                           size: 48
                           size-max: 48
                           layout: {
                             elementary
                             usage: {
                               display
                               category: ALPHANUMERIC(6)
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
  $ tramabol snapshot.cob
  00 bcd   
  Terminated with status: 0
  $ tramabol arith.cob
  B1 3 0200140000
  B2 10 11
  B3 10 06
  Terminated with status: 0
  $ tramabol handlers.cob
  H1 err 95 11 12
  H2 err 11 12 95
  H3 ok 11 12 13
  H4 95 11
  H5 err 10 20
  H6 2 0101030405
  H7 3 0102090405
  H8 4 0102030205
  H9 inner ok 12 14
  Terminated with status: 0
  $ tramabol compute.cob
  C1 3 0000030000
  C2 02 02.33
  C3 err 42 42.00 1
  C4 ok 42 42.00
  C5 err 01 01.00
  C6 01 01.00
  C7 42 2
  C9 4 0000000400
  Terminated with status: 0
  $ tramabol compute.cob --fatal-division-by-zero
  C1 3 0000030000
  C2 02 02.33
  C3 err 42 42.00 1
  C4 ok 42 42.00
  C5 err 01 01.00
  compute.cob:36.26-36.31:
    33                NOT ON SIZE ERROR DISPLAY "C5 ok " A " " B.
    34         *    division by zero, not handled
    35              MOVE 1 TO A. MOVE 1 TO B.
    36 >            COMPUTE A, B = 5 / Z.
  ----                             ^^^^^
    37              DISPLAY "C6 " A " " B.
    38         *    size error, not handled (truncation)
  Error: Size error: division by zero
  [1]
  $ tramabol compute.cob --fatal-size-error
  C1 3 0000030000
  C2 02 02.33
  C3 err 42 42.00 1
  C4 ok 42 42.00
  C5 err 01 01.00
  compute.cob:36.26-36.31:
    33                NOT ON SIZE ERROR DISPLAY "C5 ok " A " " B.
    34         *    division by zero, not handled
    35              MOVE 1 TO A. MOVE 1 TO B.
    36 >            COMPUTE A, B = 5 / Z.
  ----                             ^^^^^
    37              DISPLAY "C6 " A " " B.
    38         *    size error, not handled (truncation)
  Error: Size error: division by zero
  [1]
  $ tramabol fatal.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 1 };
           record_definition = {
             record: C
             storage: WORKING-STORAGE
             item: {
               qualname: C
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
            { Types.record_data_ptr = <opaque>; record_data_size = 2 };
            record_definition = {
              record: A
              storage: WORKING-STORAGE
              item: {
                qualname: A
                offset: 0
                size: 16
                size-max: 16
                layout: {
                  elementary
                  usage: {
                    display
                    category: NUMERIC(digits = 2, scale = 0, signed = false)
                  }
                }
              }
            } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: -TMP-1
              storage: WORKING-STORAGE
              item: {
                qualname: -TMP-1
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
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = " ";
             fixed_field_info =
             { field_definition = {
                 qualname: C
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
            { fixed_field = "  ";
              fixed_field_info =
              { field_definition = {
                  qualname: A
                  offset: 0
                  size: 16
                  size-max: 16
                  layout: {
                    elementary
                    usage: {
                      display
                      category: NUMERIC(digits = 2, scale = 0, signed = false)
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
          [|IR_move {
              source =
              { data_field = (Constant_field 0/int32); data_ref_loc = <opaque>;
                data_refmod = None };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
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
                data_ref_loc = <opaque>; data_refmod = None }};
            IR_evaluate_decimal {
              evaluated =
              (Arith_operand
                 { field_ref = (Constant_field 42/int32);
                   field_ref_loc = <opaque> });
              into = 0};
            IR_record_exception {
              flag =
              { field_ref =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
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
                field_ref_loc = <opaque> };
              recorded = (Size_condition Any_size_error)};
            IR_store_decimal {stored = 0;
              store_target =
              { target =
                { field_ref =
                  Field_in_memory {field = (Fixed_field "  ");
                    field_info =
                    { field_definition = {
                        qualname: A
                        offset: 0
                        size: 16
                        size-max: 16
                        layout: {
                          elementary
                          usage: {
                            display
                            category:
                             NUMERIC(digits = 2, scale = 0, signed = false)
                          }
                        }
                      }; field_initial_value = None }};
                  field_ref_loc = <opaque> };
                rounded = false };
              store_keep_on_size_error = true};
            IR_record_exception {
              flag =
              { field_ref =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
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
                field_ref_loc = <opaque> };
              recorded = (Size_condition Any_size_error)};
            IR_store_decimal {stored = 0;
              store_target =
              { target =
                { field_ref =
                  Field_in_memory {field = (Fixed_field " ");
                    field_info =
                    { field_definition = {
                        qualname: C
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
                  field_ref_loc = <opaque> };
                rounded = false };
              store_keep_on_size_error = true};
            IR_record_exception {
              flag =
              { field_ref =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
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
                field_ref_loc = <opaque> };
              recorded = (Size_condition Any_size_error)}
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
                      qualname: -TMP-1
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
                field_ref_loc = <opaque> };
              relation = Equal;
              right =
              { field_ref = (Constant_field 1/int32); field_ref_loc = <opaque>
                }};
            if_true = 2; if_false = 1}
          };
        { block_stmts =
          [|IR_move {
              source =
              { data_field = (Constant_field 0/int32); data_ref_loc = <opaque>;
                data_refmod = None };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field "  ");
                  field_info =
                  { field_definition = {
                      qualname: A
                      offset: 0
                      size: 16
                      size-max: 16
                      layout: {
                        elementary
                        usage: {
                          display
                          category:
                           NUMERIC(digits = 2, scale = 0, signed = false)
                        }
                      }
                    }; field_initial_value = None }};
                data_ref_loc = <opaque>; data_refmod = None }};
            IR_move {
              source =
              { data_field = (Constant_field 0/int32); data_ref_loc = <opaque>;
                data_refmod = None };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: C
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
                data_ref_loc = <opaque>; data_refmod = None }};
            IR_arithmetic {operator = Add;
              operand =
              { field_ref = (Constant_field 5/int32); field_ref_loc = <opaque>
                };
              target =
              { target =
                { field_ref =
                  Field_in_memory {field = (Fixed_field "  ");
                    field_info =
                    { field_definition = {
                        qualname: A
                        offset: 0
                        size: 16
                        size-max: 16
                        layout: {
                          elementary
                          usage: {
                            display
                            category:
                             NUMERIC(digits = 2, scale = 0, signed = false)
                          }
                        }
                      }; field_initial_value = None }};
                  field_ref_loc = <opaque> };
                rounded = false };
              keep_on_size_error = false};
            IR_arithmetic {operator = Add;
              operand =
              { field_ref = (Constant_field 5/int32); field_ref_loc = <opaque>
                };
              target =
              { target =
                { field_ref =
                  Field_in_memory {field = (Fixed_field " ");
                    field_info =
                    { field_definition = {
                        qualname: C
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
                  field_ref_loc = <opaque> };
                rounded = false };
              keep_on_size_error = false};
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "  ");
                       field_info =
                       { field_definition = {
                           qualname: A
                           offset: 0
                           size: 16
                           size-max: 16
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 2, scale = 0, signed = false)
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
                           qualname: C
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
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout });
            IR_evaluate_decimal {
              evaluated =
              (Arith_operand
                 { field_ref = (Constant_field 42/int32);
                   field_ref_loc = <opaque> });
              into = 0};
            IR_store_decimal {stored = 0;
              store_target =
              { target =
                { field_ref =
                  Field_in_memory {field = (Fixed_field "  ");
                    field_info =
                    { field_definition = {
                        qualname: A
                        offset: 0
                        size: 16
                        size-max: 16
                        layout: {
                          elementary
                          usage: {
                            display
                            category:
                             NUMERIC(digits = 2, scale = 0, signed = false)
                          }
                        }
                      }; field_initial_value = None }};
                  field_ref_loc = <opaque> };
                rounded = false };
              store_keep_on_size_error = false};
            IR_store_decimal {stored = 0;
              store_target =
              { target =
                { field_ref =
                  Field_in_memory {field = (Fixed_field " ");
                    field_info =
                    { field_definition = {
                        qualname: C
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
                  field_ref_loc = <opaque> };
                rounded = false };
              store_keep_on_size_error = false};
            (IR_display
               { data_refs =
                 [|{ data_field =
                     Field_in_memory {field = (Fixed_field "  ");
                       field_info =
                       { field_definition = {
                           qualname: A
                           offset: 0
                           size: 16
                           size-max: 16
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 2, scale = 0, signed = false)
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
                           qualname: C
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
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = IR_stop {optional_status = None} };
        { block_stmts =
          [|(IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "guarded ");
                     data_ref_loc = <opaque>; data_refmod = None };
                   { data_field =
                     Field_in_memory {field = (Fixed_field "  ");
                       field_info =
                       { field_definition = {
                           qualname: A
                           offset: 0
                           size: 16
                           size-max: 16
                           layout: {
                             elementary
                             usage: {
                               display
                               category:
                                NUMERIC(digits = 2, scale = 0, signed = false)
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
                           qualname: C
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
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = (IR_goto 1) }
        |];
      proc_entry = 0 }
    }
  $ tramabol fatal.cob
  guarded 42 0
  05 5
  42 2
  Terminated with status: 0
  $ tramabol fatal.cob --fatal-size-error
  guarded 42 0
  05 5
  fatal.cob:13.11-13.28:
    10              MOVE 0 TO A C.
    11              ADD 5 TO A, C.
    12              DISPLAY A " " C.
    13 >            COMPUTE A, C = 42.
  ----              ^^^^^^^^^^^^^^^^^
    14              DISPLAY A " " C.
    15              STOP RUN.
  Error: Size error
  [1]
  $ tramabol remainder.cob
  D1 err 7 01
  D2 3 01
  D3 ok 6 02
  D4 3 0000010000
  D5 14 02
  D6 014 02
  D7 3.3 0.10
  D8 1 2.00
  D9 3 01
  D10 err 7 77
  D11 7 77
  D12 err 7 0.00
  D13 ok 83 1
  Terminated with status: 0
  $ tramabol remainder.cob --iso-remainder
  D1 err 7 77
  D2 3 01
  D3 ok 6 02
  D4 3 0000010000
  D5 14 02
  D6 014 02
  D7 3.3 0.10
  D8 1 2.00
  D9 3 01
  D10 err 7 77
  D11 7 77
  D12 err 7 0.00
  D13 ok 83 1
  Terminated with status: 0
  $ tramabol remainder.cob --fatal-division-by-zero
  D1 err 7 01
  D2 3 01
  D3 ok 6 02
  D4 3 0000010000
  D5 14 02
  D6 014 02
  D7 3.3 0.10
  D8 1 2.00
  D9 3 01
  D10 err 7 77
  remainder.cob:53.11-53.48:
    50              DIVIDE Z INTO 10 GIVING Q REMAINDER R
    51                ON SIZE ERROR DISPLAY "D10 err " Q " " R
    52                NOT ON SIZE ERROR DISPLAY "D10 ok " Q " " R.
    53 >            DIVIDE Z INTO 10 GIVING Q REMAINDER R.
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    54              DISPLAY "D11 " Q " " R.
    55         *    remainder size error
  Error: Size error: division by zero
  [1]
  $ tramabol remainder.cob --fatal-size-error
  D1 err 7 01
  remainder.cob:23.11-23.49:
    20                NOT ON SIZE ERROR DISPLAY "D1 ok " Q " " R.
    21         *    quotient size error, not handled
    22              MOVE 7 TO Q. MOVE 77 TO R.
    23 >            DIVIDE 3 INTO 100 GIVING Q REMAINDER R.
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    24              DISPLAY "D2 " Q " " R.
    25         *    no error
  Error: Size error
  [1]
  $ tramabol zero-divisor.cob
  Z1 2 10020
  Terminated with status: 0
  $ tramabol zero-divisor.cob --fatal-division-by-zero
  zero-divisor.cob:11.11-11.35:
     8          PROCEDURE DIVISION.
     9         *    the first target makes the divisor of the second zero
    10              MOVE 4 TO I. MOVE "10020" TO T.
    11 >            DIVIDE E(I) INTO I, E(I).
  ----              ^^^^^^^^^^^^^^^^^^^^^^^^
    12              DISPLAY "Z1 " I " " T.
    13              STOP RUN.
  Error: Size error: division by zero
  [1]

Subscripts of later targets use what earlier targets stored; cobc -debug
reports the same out-of-bounds subscripts.

  $ tramabol bound-move.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 5 };
           record_definition = {
             record: T
             storage: WORKING-STORAGE
             item: {
               qualname: T
               offset: 0
               size: 40
               size-max: 40
               layout: {
                 structure
                 fields: {
                   table
                   offset: 0
                   size: 40
                   size-max: 40
                   range: {
                     span: fixed-length: 5
                   }
                   field: {
                     qualname: A IN T
                     leading ranges: 1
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
                   }
                 }
               }
             }
           } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: I
              storage: WORKING-STORAGE
              item: {
                qualname: I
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
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = " ";
             fixed_field_info =
             { field_definition = {
                 qualname: A IN T
                 leading ranges: 1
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
           access_ranges = [Fixed_range {max = 5; stride = 1}] };
          { access_field =
            { fixed_field = "     ";
              fixed_field_info =
              { field_definition = {
                  qualname: T
                  offset: 0
                  size: 40
                  size-max: 40
                  layout: {
                    structure
                    fields: {
                      table
                      offset: 0
                      size: 40
                      size-max: 40
                      range: {
                        span: fixed-length: 5
                      }
                      field: {
                        qualname: A IN T
                        leading ranges: 1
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
                      }
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = " ";
              fixed_field_info =
              { field_definition = {
                  qualname: I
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
            access_ranges = [] }
          ]
        };
      local_storage = { storage_records = []; storage_fields = [] } };
    module_proc =
    { proc_blocks =
      [|{ block_stmts =
          [|IR_move {
              source =
              { data_field = (Constant_field 9/int32); data_ref_loc = <opaque>;
                data_refmod = None };
              target =
              { data_field =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: I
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
                data_ref_loc = <opaque>; data_refmod = None }}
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
                      qualname: I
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
             Subscript_exception {
               index =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: I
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
               max = 5})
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
                      qualname: I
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
              { field_ref = (Constant_field 5/int32); field_ref_loc = <opaque>
                }};
            if_true = 1; if_false = 3}
          };
        { block_stmts =
          [|IR_move {
              source =
              { data_field = (Constant_field 9/int32); data_ref_loc = <opaque>;
                data_refmod = None };
              target =
              { data_field =
                Field_in_memory {
                  field =
                  (Table_field
                     { cell_first_field = (Fixed_field " ");
                       cell_index_field =
                       { field_ref =
                         Field_in_memory {field = (Fixed_field " ");
                           field_info =
                           { field_definition = {
                               qualname: I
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
                       cell_index_max = 5; cell_stride = 1 });
                  field_info =
                  { field_definition = {
                      qualname: A IN T
                      leading ranges: 1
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
                data_ref_loc = <opaque>; data_refmod = None }};
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "not reached");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = IR_stop {optional_status = None} }
        |];
      proc_entry = 0 }
    }
  $ tramabol bound-move.cob
  bound-move.cob:9.26-9.27:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            MOVE 9 TO I, A(I).
  ----                             ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
  $ tramabol bound-add.cob
  bound-add.cob:9.25-9.26:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            ADD 8 TO I, A(I).
  ----                            ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
  $ tramabol bound-compute.cob
  bound-compute.cob:9.24-9.25:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            COMPUTE I, A(I) = 9.
  ----                           ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
  $ tramabol bound-remainder.cob --show
  { module_memory = <cob_module>; module_unit = <opaque>;
    module_data =
    { map = <opaque>;
      working_storage =
      { storage_records =
        [{ record_memory =
           { Types.record_data_ptr = <opaque>; record_data_size = 5 };
           record_definition = {
             record: T
             storage: WORKING-STORAGE
             item: {
               qualname: T
               offset: 0
               size: 40
               size-max: 40
               layout: {
                 structure
                 fields: {
                   table
                   offset: 0
                   size: 40
                   size-max: 40
                   range: {
                     span: fixed-length: 5
                   }
                   field: {
                     qualname: A IN T
                     leading ranges: 1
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
                   }
                 }
               }
             }
           } };
          { record_memory =
            { Types.record_data_ptr = <opaque>; record_data_size = 1 };
            record_definition = {
              record: I
              storage: WORKING-STORAGE
              item: {
                qualname: I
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
              record: -TMP-1
              storage: WORKING-STORAGE
              item: {
                qualname: -TMP-1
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
            } }
          ];
        storage_fields =
        [{ access_field =
           { fixed_field = " ";
             fixed_field_info =
             { field_definition = {
                 qualname: A IN T
                 leading ranges: 1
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
           access_ranges = [Fixed_range {max = 5; stride = 1}] };
          { access_field =
            { fixed_field = "     ";
              fixed_field_info =
              { field_definition = {
                  qualname: T
                  offset: 0
                  size: 40
                  size-max: 40
                  layout: {
                    structure
                    fields: {
                      table
                      offset: 0
                      size: 40
                      size-max: 40
                      range: {
                        span: fixed-length: 5
                      }
                      field: {
                        qualname: A IN T
                        leading ranges: 1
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
                      }
                    }
                  }
                }; field_initial_value = None }
              };
            access_ranges = [] };
          { access_field =
            { fixed_field = " ";
              fixed_field_info =
              { field_definition = {
                  qualname: I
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
            access_ranges = [] }
          ]
        };
      local_storage = { storage_records = []; storage_fields = [] } };
    module_proc =
    { proc_blocks =
      [|{ block_stmts =
          [|IR_compute {
              expr =
              Arith_binop {
                left =
                (Arith_operand
                   { field_ref = (Constant_field 19/int32);
                     field_ref_loc = <opaque> });
                operator = Quotient;
                right =
                (Arith_operand
                   { field_ref = (Constant_field 2/int32);
                     field_ref_loc = <opaque> });
                loc = <opaque>};
              target =
              { target =
                { field_ref =
                  Field_in_memory {field = (Fixed_field " ");
                    field_info =
                    { field_definition = {
                        qualname: I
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
                rounded = false };
              keep_on_size_error = false}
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
                      qualname: I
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
             Subscript_exception {
               index =
               { field_ref =
                 Field_in_memory {field = (Fixed_field " ");
                   field_info =
                   { field_definition = {
                       qualname: I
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
               max = 5})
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
                      qualname: I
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
              { field_ref = (Constant_field 5/int32); field_ref_loc = <opaque>
                }};
            if_true = 1; if_false = 3}
          };
        { block_stmts =
          [|IR_divide_remainder {
              dividend =
              { field_ref = (Constant_field 19/int32); field_ref_loc = <opaque>
                };
              divisor =
              { field_ref = (Constant_field 2/int32); field_ref_loc = <opaque>
                };
              quotient_scale =
              { field_ref =
                Field_in_memory {field = (Fixed_field " ");
                  field_info =
                  { field_definition = {
                      qualname: -TMP-1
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
                field_ref_loc = <opaque> };
              remainder =
              { field_ref =
                Field_in_memory {
                  field =
                  (Table_field
                     { cell_first_field = (Fixed_field " ");
                       cell_index_field =
                       { field_ref =
                         Field_in_memory {field = (Fixed_field " ");
                           field_info =
                           { field_definition = {
                               qualname: I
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
                       cell_index_max = 5; cell_stride = 1 });
                  field_info =
                  { field_definition = {
                      qualname: A IN T
                      leading ranges: 1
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
                field_ref_loc = <opaque> };
              keep_on_size_error = false};
            (IR_display
               { data_refs =
                 [|{ data_field = (Constant_field "not reached");
                     data_ref_loc = <opaque>; data_refmod = None }
                   |];
                 advancing = true; display_target = Display_upon_sysout })
            |];
          block_term = IR_stop {optional_status = None} }
        |];
      proc_entry = 0 }
    }
  $ tramabol bound-remainder.cob
  bound-remainder.cob:9.49-9.50:
     6          01 T.
     7             05 A PIC 9 OCCURS 5.
     8          PROCEDURE DIVISION.
     9 >            DIVIDE 2 INTO 19 GIVING I REMAINDER A(I).
  ----                                                    ^
    10              DISPLAY "not reached".
    11              STOP RUN.
  Error: Index is out of bounds: got 9, expected in [1..5]
  [1]
