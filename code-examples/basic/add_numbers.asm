; add_numbers.asm - Simple addition program
; Difficulty: Beginner
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    num1 dq 15          ; First number
    num2 dq 25          ; Second number
    result dq 0         ; Result storage

section .text
    global _start

_start:
    ; Load numbers into registers
    mov rax, [num1]     ; Load first number into RAX
    mov rbx, [num2]     ; Load second number into RBX

    ; Perform addition
    add rax, rbx        ; RAX = RAX + RBX

    ; Store result
    mov [result], rax   ; Store result in memory

    ; Exit program
    mov rax, 60         ; syscall number (exit)
    mov rdi, 0          ; exit code
    syscall
