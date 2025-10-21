section .data
    welcome_msg db 'Interrupt Handling Example', 10, 'Press Ctrl+C to trigger interrupt', 10, 0
    welcome_len equ $ - welcome_msg - 1
    interrupt_msg db 'Interrupt received! Program will now exit.', 10, 0
    interrupt_len equ $ - interrupt_msg - 1
    setup_msg db 'Setting up signal handler...', 10, 0
    setup_len equ $ - setup_msg - 1

section .text
    global _start

extern signal
extern write
extern exit

; Signal constants
SIGINT equ 2

_start:
    ; Print welcome message
    mov rdi, 1                 ; stdout
    mov rsi, welcome_msg       ; message
    mov rdx, welcome_len       ; length
    call write

    ; Print setup message
    mov rdi, 1                 ; stdout
    mov rsi, setup_msg         ; message
    mov rdx, setup_len         ; length
    call write

    ; Set up signal handler for SIGINT (Ctrl+C)
    mov rdi, SIGINT            ; signal number
    mov rsi, interrupt_handler ; handler function
    call signal

    ; Infinite loop waiting for interrupt
.wait_loop:
    jmp .wait_loop

; Interrupt handler function
interrupt_handler:
    ; Print interrupt message
    mov rdi, 1                 ; stdout
    mov rsi, interrupt_msg     ; message
    mov rdx, interrupt_len     ; length
    call write

    ; Exit program
    mov rdi, 0                 ; exit status
    call exit

; Note: This example requires linking with libc
; Compilation instructions:
; nasm -f elf64 interrupt_handling.asm -o interrupt_handling.o
; gcc -no-pie interrupt_handling.o -o interrupt_handling
