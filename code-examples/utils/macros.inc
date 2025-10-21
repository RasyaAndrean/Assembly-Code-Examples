; macros.inc - Useful macros for assembly programming ; This file contains
common macros that can be included in assembly programs ; Macro to print a
string ; Usage: PRINT_STRING string_address, string_length %macro PRINT_STRING 2
mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, %1 ; string address mov rdx,
%2 ; string length syscall %endmacro ; Macro to print a newline ; Usage:
PRINT_NEWLINE %macro PRINT_NEWLINE 0 mov rax, 1 ; sys_write mov rdi, 1 ; stdout
mov rsi, newline ; newline character mov rdx, 1 ; length syscall %endmacro ;
Macro to exit program ; Usage: EXIT exit_code %macro EXIT 1 mov rax, 60 ;
sys_exit mov rdi, %1 ; exit code syscall %endmacro ; Macro to zero a register ;
Usage: ZERO_REG register %macro ZERO_REG 1 xor %1, %1 %endmacro ; Macro to swap
two registers ; Usage: SWAP_REGS reg1, reg2 %macro SWAP_REGS 2 xor %1, %2 xor
%2, %1 xor %1, %2 %endmacro
