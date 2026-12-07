(**************************************************************************)
(*                                                                        *)
(*                        SuperBOL OSS Studio                             *)
(*                                                                        *)
(*  Copyright (c) 2022-2026 OCamlPro SAS                                  *)
(*                                                                        *)
(* All rights reserved.                                                   *)
(* This source code is licensed under the GNU Affero General Public       *)
(* License version 3 found in the LICENSE.md file in the root directory   *)
(* of this source tree.                                                   *)
(*                                                                        *)
(**************************************************************************)

(* Type variables used in this file:

   - ['f]: type of field values;

   - ['r]: type of record memory, where named fields are stored;

   - ['m]: type of module-specifc memory. *)

open Cobol_common.Srcloc.TYPES

module NEL = Cobol_common.Basics.NEL

(* --- *)

(** {2 Data representation}

    Representations are parametric in the type ['f] of field values, as well as
    the type ['r] of record memory. *)

(** General-purpose reference to a data field; comes with a source location. *)
type 'f field_reference =
  {
    field_ref: 'f field;
    field_ref_loc: srcloc [@opaque];
  }

(** Manipulated COBOL fields may either be constant or lie in memory. *)
and 'f field =
  | Constant_field of 'f immutable_field
  | Field_in_memory of
      {
        field: 'f resolved_field;
        field_info: 'f field_definition_info;
      } (** A field for which we can compute the location in the record. *)

(** We directly map immutable fields with their value representation. *)
and 'f immutable_field =
  'f

(** A field in memory is addressable and may have an initial value.  It always
    comes from a definition in a COBOL source. *)
and 'f field_definition_info =
  {                               (* CHECKME: may we need the record handle?  *)
    field_definition:
      Cobol_data.Types.field_definition with_loc
      [@printer Cobol_data.Printer.pp_field_definition'];
    field_initial_value: 'f immutable_field option;
  }

(** Resolved fields may either be fixed, or require access to already known
    indexing data. *)
and 'f resolved_field =
  | Fixed_field of 'f
  | Table_field of 'f resolved_table_cell

and 'f resolved_table_cell =
  {
    cell_first_field: 'f resolved_field;
    cell_index_field: 'f field_reference;
    cell_index_max: int;
    cell_stride: int;                          (* in bytes, between two cells *)
  }

(** Handle for record memory: associates a memory with its definition. *)
and 'r record_handle =
  {
    record_memory: 'r;
    record_definition:
      Cobol_data.Types.record
      [@printer Cobol_data.Printer.pp_record];
  }

[@@deriving show { with_path = false }]

(** {2 Module representation}

    In addition to the type variables above, the type of modules is parametric
    in the type ['m] of module memory. *)

module FIELDS_MAP = Cobol_unit.Resolver_map

(** Named fields are always associated with fields that lie in memory (immutable
    fields typically come from literals in source programs). *)
type 'f fields_map = 'f field_access FIELDS_MAP.t

and 'f field_access =
  {
    access_field: 'f fixed_mutable_field;
    access_ranges: 'f access_range list;
  }

(** A field that is at a fixed location in a record. *)
and 'f fixed_mutable_field =
  {
    fixed_field: 'f;
    fixed_field_info: 'f field_definition_info;
  }

and 'f access_range =
  | Fixed_range of
      {
        max: int;
        stride: int;                       (* size of an occurrence, in bytes *)
      }
  | Depending_range of
      {
        min: int;
        max: int;
        stride: int;
        odo_field: 'f fixed_mutable_field;
      }

[@@deriving show { with_path = false }]

(** General-purpose reference to data, based on a given field, with optional
    reference modification. *)
type 'f data_reference =
  {
    data_field: 'f field;
    data_ref_loc: srcloc [@opaque];
    data_refmod: 'f refmod option;
  }

and 'f refmod =
  {
    refmod_left: 'f field_reference;
    refmod_length: 'f field_reference option;
  }

[@@deriving show { with_path = false }]

type 'f arithmetic_expression =
  | Arith_operand of 'f field_reference
  | Arith_negation of 'f arithmetic_expression
  | Arith_binop of
      {
        left: 'f arithmetic_expression;
        operator: arithmetic_binop;
        right: 'f arithmetic_expression;
        loc: srcloc [@opaque];
      }

and arithmetic_binop =
  | Sum
  | Difference
  | Product
  | Quotient
  | Power

[@@deriving show { with_path = false }]

(** {2 Exceptions}

    Constructors follow the ISO EC-... names.  These names form a hierarchy:
    for instance, the class EC-SIZE holds EC-SIZE-ZERO-DIVIDE. *)

(** Exceptions that end the program, grouped by class. *)
type cobol_exception =
  | Bound of bound_exception                                      (* EC-BOUND *)
  | Size of size_exception                                        (* EC-SIZE *)

and bound_exception =
  | Subscript_out_of_bounds                             (* EC-BOUND-SUBSCRIPT *)
  | Invalid_refmod                                      (* EC-BOUND-REF-MOD *)

and size_exception =
  | Division_by_zero                                   (* EC-SIZE-ZERO-DIVIDE *)
  | Other_size_error                                   (* other EC-SIZE-* *)

(** Queries on the exceptions that the last operation raised.  Only operations
    that can raise exceptions count. *)
and exception_condition =
  | Size_condition of size_condition                               (* EC-SIZE *)
  | Overflow_condition                                    (* EC-OVERFLOW, any *)
  | Accept_condition                      (* EC-SCREEN, any, or EC-IMP-ACCEPT *)
  | Display_condition                    (* EC-SCREEN, any, or EC-IMP-DISPLAY *)

(** Queries on the exceptions of the EC-SIZE class. *)
and size_condition =
  | Any_size_error                           (* EC-SIZE, any *)
  | Division_by_zero_raised                  (* EC-SIZE-ZERO-DIVIDE *)
  | Division_by_zero_raised_at of            (* EC-SIZE-ZERO-DIVIDE, at a [/] *)
      (srcloc [@opaque])

[@@deriving show { with_path = false }]

(** Fatal exceptions, with the data that describes them. *)
type 'f fatal_exception =
  | Subscript_exception of
      {
        index: 'f field_reference;
        max: int;                                    (* the minimum is 1 *)
      }
  | Refmod_offset_exception of
      {
        offset: 'f field_reference;
        size: int;                       (* of the modified field, in bytes *)
      }
  | Refmod_length_exception of
      {
        offset: 'f field_reference;
        length: 'f field_reference;
        size: int;                       (* of the modified field, in bytes *)
      }
  | Division_by_zero_exception
  | Size_error_exception

[@@deriving show { with_path = false }]

(** Atomic conditions: logical connectives are expressed with branches. *)
type 'f condition =
  | Cond_compare of
      {
        left: 'f field_reference;
        relation: relation;
        right: 'f field_reference;
      }
  | Cond_numeric_compare of
      {
        left: 'f arithmetic_expression;
        relation: relation;
        right: 'f arithmetic_expression;
      }
  | Cond_class of
      {
        subject: 'f field_reference;
        class_test: class_test;
      }
  | Cond_exception_raised of
      exception_condition

and relation =
  | Equal
  | Less
  | Greater

and class_test =
  | Is_numeric
  | Is_alphabetic
  | Is_alphabetic_lower
  | Is_alphabetic_upper

[@@deriving show { with_path = false }]

let pp_fields_map pe =
  FIELDS_MAP.pp @@ pp_field_access pe

(** Structure that gathers elements from the DATA DIVISION of a module. *)
type ('f, 'r) data =
  {
    map: 'f fields_map [@opaque];
    working_storage: ('f, 'r) memory_storage;
    local_storage: ('f, 'r) memory_storage;
  }

and ('f, 'r) memory_storage =
  {
    storage_records: 'r record_handle list;
    storage_fields: 'f field_access list;
  }

[@@deriving show { with_path = false }]

(** Register that holds the full-precision result of an arithmetic expression,
    between the IR statements that translate a single COBOL statement. *)
type decimal_register = int
[@@deriving show]

(** Straight-line statements for the PROCEDURE DIVISION, which cannot branch.
    Each evaluates all the references it uses before it stores anything.  All
    store into a single target, except INSPECT, STRING and UNSTRING. *)
type 'f straight_statement =
  | IR_display of
      'f display
  | IR_move of                                      (* a single target *)
      {
        source: 'f data_reference;
        target: 'f data_reference;
      }
  | IR_arithmetic of
      {
        operator: arithmetic_operator;
        operand: 'f field_reference;
        target: 'f arithmetic_target;
        keep_on_size_error: bool;
      }
      (** [target := target operator operand].  On a size error, the operation
          keeps its target unchanged if [keep_on_size_error] holds.
          Otherwise, it truncates the result. *)
  | IR_compute of
      {
        expr: 'f arithmetic_expression;
        target: 'f arithmetic_target;
        keep_on_size_error: bool;
      }
      (** [target := expr], with the same handling of size errors as
          {!IR_arithmetic}. *)
  | IR_divide_remainder of
      {
        dividend: 'f field_reference;
        divisor: 'f field_reference;
        quotient_scale: 'f field_reference;
        remainder: 'f field_reference;
        keep_on_size_error: bool;
      }
      (** [remainder := dividend - trunc (dividend / divisor) * divisor].  The
          quotient is truncated to the scale of [quotient_scale].  This field
          has the definition of the quotient of the DIVIDE statement, and the
          operation may change it. *)
  | IR_inspect of
      {
        inspected: 'f data_reference;
        inspection: 'f field_reference inspection;
      }
  | IR_string of
      'f data_reference concatenation
  | IR_unstring of
      'f data_reference splitting
  | IR_accept of
      'f data_reference acceptance
  | IR_evaluate_decimal of
      {
        evaluated: 'f arithmetic_expression;
        into: decimal_register;
      }
      (** Evaluates an expression, at full precision, without storing it in
          any field. *)
  | IR_store_decimal of
      {
        stored: decimal_register;
        store_target: 'f arithmetic_target;
        store_keep_on_size_error: bool;
      }
  | IR_record_exception of
      {
        flag: 'f field_reference;
        recorded: exception_condition;
      }
      (** Sets [flag] to [1] if the operation right before raised an exception
          that satisfies [recorded], and leaves it unchanged otherwise. *)

and 'f display =
  {
    data_refs: 'f data_reference array;
    advancing: bool;
    display_target: display_target;
  }

and display_target =
  | Display_upon_sysout
  | Display_upon_syserr
  | Display_upon_printer
  | Display_upon_environment_name                     (* exactly one item *)
  | Display_upon_environment_value                    (* exactly one item *)
  | Display_upon_argument_number                      (* exactly one item *)
  | Display_upon_command_line                         (* exactly one item *)

and arithmetic_operator =
  | Add
  | Subtract
  | Multiply
  | Divide

and 'f arithmetic_target =
  {
    target: 'f field_reference;
    rounded: bool;
  }

(** Operations of INSPECT statements, applied in sequence, with operands of
    type ['a]. *)
and 'a inspection =
  {
    inspect_mode: inspect_mode;
    inspect_operations: 'a inspect_operation list;
  }

and inspect_mode =
  | Inspect_tallying
  | Inspect_replacing
  | Inspect_converting

and 'a inspect_operation =
  {
    inspect_region: 'a inspect_delimiter list;                    (* in order *)
    inspect_action: 'a inspect_action;
  }

and 'a inspect_delimiter =
  | Inspect_before of 'a
  | Inspect_after of 'a

and 'a inspect_action =
  | Inspect_characters of                           (* counter or replacement *)
      'a
  | Inspect_occurrences of
      {
        scope: inspect_scope;
        pattern: 'a;
        data: 'a;                                   (* counter or replacement *)
      }
  | Inspect_conversion of
      {
        from: 'a;
        into: 'a;
      }

and inspect_scope =
  | Inspect_all
  | Inspect_leading
  | Inspect_first

(** STRING statements, with operands of type ['a]. *)
and 'a concatenation =
  {
    concat_target: 'a;
    concat_pointer: 'a option;
    concat_parts: 'a concat_part list;
  }

and 'a concat_part =
  {
    part_delimiter: 'a option;                     (* [None] for SIZE *)
    part_sources: 'a list;
  }

(** UNSTRING statements, with operands of type ['a]. *)
and 'a splitting =
  {
    split_source: 'a;
    split_pointer: 'a option;
    split_delimiters: 'a split_delimiter list;
    split_targets: 'a split_target list;
    split_tallying: 'a option;
  }

and 'a split_delimiter =
  {
    delimiter: 'a;
    delimiter_all: bool;
  }

and 'a split_target =
  {
    split_into: 'a;
    split_delimiter_in: 'a option;
    split_count: 'a option;
  }

(** ACCEPT statements, with operands of type ['a]. *)
and 'a acceptance =
  {
    accept_target: 'a;
    accept_source: 'a accept_source;
  }

and 'a accept_source =
  | Accept_standard_input
  | Accept_date
  | Accept_date_yyyymmdd
  | Accept_day
  | Accept_day_yyyyddd
  | Accept_day_of_week
  | Accept_time
  | Accept_user_name
  | Accept_exception_status
  | Accept_environment of 'a                 (* value of the given variable *)
  | Accept_environment_value
  | Accept_argument_value
  | Accept_command_line

[@@deriving show { with_path = false }]

(** Control-flow graph of basic blocks, where every block is designated by its
    index in [proc_blocks]. *)
type 'f procedure =
  {
    proc_blocks: 'f basic_block array;
    proc_entry: label;
  }

and 'f basic_block =
  {
    block_stmts: 'f straight_statement with_loc array;
    block_term: 'f terminator with_loc;
  }

(** Index of a {e basic block} in its enclosing procedure; see {!procedure}. *)
and label = int

(** Statements that end a basic block. *)
and 'f terminator =
  | IR_goto of label
  | IR_branch of
      {
        condition: 'f condition;
        if_true: label;
        if_false: label;
      }
  | IR_goto_depending of
      {
        selector: 'f field_reference;
        targets: label NEL.t;
        default: label;
      }
  | IR_perform of
      {
        entry: label;
        exit_point: exit_point;
        return_to: label;
      }
  | IR_perform_exit of
      {
        exit_points: exit_point NEL.t;
        fallthrough: label;
      }
  | IR_set_counter of                                (* initializes a counter *)
      {
        counter: counter;
        count: 'f field_reference;
        next: label;
      }
  | IR_count_down of                                (* decrements the counter *)
      {
        counter: counter;
        if_positive: label;                 (* where to jump if positive *)
        if_zero: label;                     (* where to jump if zero already  *)
      }
  | IR_fatal of 'f fatal_exception          (* ends the run unit; uncatchable *)
  | IR_stop of
      {
        optional_status: 'f data_reference option;
      }
  | IR_goback
  | IR_exit_program of
      {
        fallthrough: label;                (* continuation for a main program *)
      }

(** Iteration counter, for [PERFORM ... TIMES] statements. *)
and counter = int

(** End of a paragraph or section, designated by the label of its first
    block, that may terminate a PERFORM. *)
and exit_point =
  | Paragraph_end of label
  | Section_end of label

[@@deriving show { with_path = false }]

type ('f, 'r, 'm) module_handle =
  {
    module_memory: 'm;
    module_unit: Cobol_unit.Types.t [@opaque];
    module_data: ('f, 'r) data;
    module_proc: 'f procedure;
  }

[@@deriving show { with_path = false }]

(* --- *)
