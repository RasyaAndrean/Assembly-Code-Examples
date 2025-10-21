# Utility Files

This directory contains utility files that can be used across different assembly programs.

## Files

1. **[macros.inc](file:///D:/assembly/code-examples/utils/macros.inc)** - A collection of useful macros for common operations
2. **[io_macros.inc](file:///D:/assembly/code-examples/utils/io_macros.inc)** - I/O utility macros for assembly programming
3. **[debug_macros.inc](file:///D:/assembly/code-examples/utils/debug_macros.inc)** - Debugging utility macros for assembly programming
4. **[testing_framework.inc](file:///D:/assembly/code-examples/utils/testing_framework.inc)** - Testing framework for assembly code

## Usage

To use the macros in your assembly programs, include the file at the top of your source code:

```nasm
%include "utils/macros.inc"
%include "utils/io_macros.inc"
%include "utils/debug_macros.inc"
%include "utils/testing_framework.inc"

section .data
    newline db 0xA

section .text
    global _start

_start:
    ZERO_REG rax        ; Zero the RAX register
    PRINT_NEWLINE       ; Print a newline character
    EXIT 0              ; Exit with status 0
```

## Available Macros

### Basic Macros ([macros.inc](file:///D:/assembly/code-examples/utils/macros.inc))

- `PRINT_STRING` - Print a string to stdout
- `PRINT_NEWLINE` - Print a newline character
- `EXIT` - Exit the program with a specified exit code
- `ZERO_REG` - Zero a register
- `SWAP_REGS` - Swap the values of two registers

### I/O Macros ([io_macros.inc](file:///D:/assembly/code-examples/utils/io_macros.inc))

- `PRINT_DECIMAL` - Print a decimal number
- Additional I/O utilities

### Debug Macros ([debug_macros.inc](file:///D:/assembly/code-examples/utils/debug_macros.inc))

- `DEBUG_PREFIX` - Print debug prefix
- `DEBUG_STRING` - Print debug string
- `DEBUG_REG` - Print register value for debugging
- `DEBUG_MEMORY` - Print memory contents for debugging

### Testing Framework ([testing_framework.inc](file:///D:/assembly/code-examples/utils/testing_framework.inc))

- `TEST_INIT` - Initialize testing framework
- `TEST_ASSERT_EQ` - Assert equality
- `TEST_ASSERT_ZERO` - Assert zero value
- `TEST_ASSERT_STR_EQ` - Assert string equality
- `TEST_ASSERT_MEM_EQ` - Assert memory equality
- `TEST_SUMMARY` - Print test summary

## Requirements

- NASM assembler (for macro support)
- Proper include path setup
