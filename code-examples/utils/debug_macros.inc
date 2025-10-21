; debug_macros.inc - Debugging utility macros for assembly programming ; This
file contains macros for debugging and testing assembly code section .data ;
Debug messages debug_prefix db "[DEBUG] ", 0 debug_prefix_len equ $ -
debug_prefix - 1 newline db 10, 0 space db " ", 0 colon db ": ", 0 section .text
; Macro to print debug prefix ; Usage: DEBUG_PREFIX %macro DEBUG_PREFIX 0 push
rax push rdi push rsi push rdx mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov
rsi, debug_prefix ; debug prefix mov rdx, debug_prefix_len ; prefix length
syscall pop rdx pop rsi pop rdi pop rax %endmacro ; Macro to print a string for
debugging ; Usage: DEBUG_STRING string_address, string_length %macro
DEBUG_STRING 2 DEBUG_PREFIX push rax push rdi push rsi push rdx mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, %1 ; string address mov rdx, %2 ; string
length syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, newline ;
newline mov rdx, 1 ; length syscall pop rdx pop rsi pop rdi pop rax %endmacro ;
Macro to print a register value for debugging ; Usage: DEBUG_REG register,
register_name %macro DEBUG_REG 2 DEBUG_PREFIX push rax push rbx push rcx push
rdx push rsi push rdi ; Print register name mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, %2 ; register name string mov rdx, %%reg_name_len ; register
name length syscall ; Print colon and space mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, colon ; colon and space mov rdx, 2 ; length syscall ; Print
register value mov rdi, %1 ; register value call print_decimal ; print value ;
Print newline mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, newline ;
newline mov rdx, 1 ; length syscall pop rdi pop rsi pop rdx pop rcx pop rbx pop
rax %%reg_name_len equ $ - %2 %endmacro ; Function to print a decimal number ;
Parameter: RDI = number to print print_decimal: push rax push rbx push rcx push
rdx push rsi push rdi mov rax, rdi ; Number to print mov rbx, 10 ; Divisor mov
rcx, 0 ; Digit counter ; Handle zero case cmp rax, 0 jne .convert mov byte
[rsp], '0' inc rcx jmp .print .convert: ; Handle negative numbers cmp rax, 0 jge
.positive neg rax push rax mov rsi, minus_sign mov rdx, 1 mov rax, 1 ; sys_write
mov rdi, 1 ; stdout syscall pop rax .positive: ; Convert number to digits cmp
rax, 0 je .print xor rdx, rdx div rbx add dl, '0' ; Convert to ASCII push rdx ;
Push digit onto stack inc rcx jmp .positive .print: ; Print digits cmp rcx, 0 je
.done pop rax mov [rsp], al mov rsi, rsp mov rdx, 1 mov rax, 1 ; sys_write mov
rdi, 1 ; stdout syscall dec rcx jmp .print .done: pop rdi pop rsi pop rdx pop
rcx pop rbx pop rax ret section .data minus_sign db '-' section .text ; Macro to
print memory contents for debugging ; Usage: DEBUG_MEMORY address, length,
description %macro DEBUG_MEMORY 3 DEBUG_PREFIX push rax push rbx push rcx push
rdx push rsi push rdi ; Print description mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, %3 ; description string mov rdx, %%desc_len ; description length
syscall ; Print colon and space mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov
rsi, colon ; colon and space mov rdx, 2 ; length syscall ; Print memory contents
in hex mov rsi, %1 ; memory address mov rcx, %2 ; number of bytes call
print_hex_dump ; Print newline mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov
rsi, newline ; newline mov rdx, 1 ; length syscall pop rdi pop rsi pop rdx pop
rcx pop rbx pop rax %%desc_len equ $ - %3 %endmacro ; Function to print hex dump
of memory ; Parameters: RSI = address, RCX = byte count print_hex_dump: push rax
push rbx push rcx push rdx push rsi push rdi .loop: cmp rcx, 0 je .done mov al,
[rsi] ; Load byte mov rbx, rax ; Save byte ; Print high nibble shr al, 4 ; Get
high nibble cmp al, 9 jle .digit1 add al, 'A' - 10 jmp .print1 .digit1: add al,
'0' .print1: mov [rsp], al mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rdx, 1
; length mov rsi, rsp syscall ; Print low nibble mov al, bl ; Restore byte and
al, 0x0F ; Get low nibble cmp al, 9 jle .digit2 add al, 'A' - 10 jmp .print2
.digit2: add al, '0' .print2: mov [rsp], al mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rdx, 1 ; length mov rsi, rsp syscall ; Print space mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, space ; space mov rdx, 1 ; length syscall
inc rsi ; Next byte dec rcx ; Decrement counter jmp .loop .done: pop rdi pop rsi
pop rdx pop rcx pop rbx pop rax ret
