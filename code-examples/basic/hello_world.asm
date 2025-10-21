; hello_world.asm - Basic "Hello, World!" program in assembly
; Difficulty: Beginner
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    msg db "Hello, World!", 0xA, 0  ; String with newline and null terminator
    len equ $ - msg - 1             ; Length of string (excluding null terminator)

section .text
    global _start

_start:
    ; Write syscall (SYS_write = 1)
    mov rax, 1          ; syscall number (write)
    mov rdi, 1          ; file descriptor (stdout = 1)
    mov rsi, msg        ; buffer address
    mov rdx, len        ; buffer length
    syscall

    ; Exit syscall (SYS_exit = 60)
    mov rax, 60         ; syscall number (exit)
    mov rdi, 0          ; exit code
    syscall
