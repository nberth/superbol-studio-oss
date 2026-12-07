(**************************************************************************)
(*                                                                        *)
(*                        SuperBOL OSS Studio                             *)
(*                                                                        *)
(*  Copyright (c) 2026 OCamlPro SAS                                       *)
(*                                                                        *)
(* All rights reserved.                                                   *)
(* This source code is licensed under the GNU Affero General Public       *)
(* License version 3 found in the LICENSE.md file in the root directory   *)
(* of this source tree.                                                   *)
(*                                                                        *)
(**************************************************************************)

open Types

let builder ~options : builder =
  Cir_builder.Types.{
    create_record_data = Record.create;
    create_field_from_definition = Field.from_definition;
    create_field_from_literal_value = Field.from_literal_value ~options;
    memory_size_in_bytes = Field.memory_bytes;
    integer_constant = (fun f -> Result.to_option (Field.as_int f));

    create_module_memory = Module.create;

    const_fields = CONST_TABLE.create 42;

    fatal_exceptions = options.fatal_exceptions;
    iso_remainder = options.iso_remainder;
  }

let manager ~options : manager =
  let checks = Field.bound_checks ~fatal_exceptions:options.fatal_exceptions in
  Cir_logic.Types.{
    mode = Det_mode;

    enter_module = Module.enter;
    leave_module = Module.leave;
    module_ws_initialized = Module.ws_initialized;
    module_ws_initialization_done = Module.ws_initialization_done;

    init_field = Field.init;
    field_value = Field.access_field_reference ~checks;
    data_value = Field.access_data_reference ~checks;

    eval_condition = Eval.condition;
    fatal_error = Field.fatal_error;

    decide = Control.decide;
    decide_int_value = Control.decide_int_value;
    set_counter = Control.set_counter;
    count_down = Control.count_down;
    stop = Control.stop;

    display_fields = Termio.display_fields;
    move = Update.move;
    inspect = Update.inspect;
    string_concat = Update.string_concat;
    unstring = Update.unstring;
    accept = Update.accept;

    arithmetic = Update.arithmetic;
    record_exception = Update.record_exception;
    compute = Update.compute;
    evaluate_decimal = Update.evaluate_decimal;
    store_decimal = Update.store_decimal;
    divide_remainder = Update.divide_remainder;
  }
