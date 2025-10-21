; io_macros.inc - I/O utility macros for assembly programming ; This file
contains macros for common input/output operations section .data ; Common
characters for I/O operations newline db 10 space db 32 section .text ; Macro to
print a string ; Usage: PRINT_STRING string_address, string_length %macro
PRINT_STRING 2 mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, %1 ; string
address mov rdx, %2 ; string length syscall %endmacro ; Macro to print a newline
; Usage: PRINT_NEWLINE %macro PRINT_NEWLINE 0 mov rax, 1 ; sys_write mov rdi, 1
; stdout mov rsi, newline ; newline character mov rdx, 1 ; length syscall
%endmacro ; Macro to print a space ; Usage: PRINT_SPACE %macro PRINT_SPACE 0 mov
rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, space ; space character mov rdx,
1 ; length syscall %endmacro ; Macro to exit program ; Usage: EXIT exit_code
%macro EXIT 1 mov rax, 60 ; sys_exit mov rdi, %1 ; exit code syscall %endmacro ;
Macro to zero a register ; Usage: ZERO_REG register %macro ZERO_REG 1 xor %1, %1
%endmacro ; Macro to swap two registers ; Usage: SWAP_REGS reg1, reg2 %macro
SWAP_REGS 2 xor %1, %2 xor %2, %1 xor %1, %2 %endmacro ; Macro to print a
register value as decimal ; Usage: PRINT_DECIMAL register %macro PRINT_DECIMAL 1
push rax push rbx push rcx push rdx push rsi push rdi mov rax, %1 ; Number to
print mov rbx, 10 ; Divisor mov rcx, 0 ; Digit counter mov rsi, rsp ; Stack
pointer for digit storage ; Handle zero case cmp rax, 0 jne .convert mov byte
[rsi], '0' inc rcx jmp .print .convert: ; Handle negative numbers cmp rax, 0 jge
.positive neg rax push rax PRINT_STRING "-", 1 pop rax .positive: ; Convert
number to digits cmp rax, 0 je .print xor rdx, rdx div rbx add dl, '0' ; Convert
to ASCII push rdx ; Push digit onto stack inc rcx jmp .positive .print: ; Print
digits cmp rcx, 0 je .done pop rax mov [rsi], al PRINT_STRING rsi, 1 dec rcx jmp
.print .done: pop rdi pop rsi pop rdx pop rcx pop rbx pop rax %endmacro
