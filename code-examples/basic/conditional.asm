; conditional.asm - Conditional execution example
; Difficulty: Beginner
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    num1 dq 15              ; First number
    num2 dq 25              ; Second number
    msg_greater db "First number is greater", 10, 0
    msg_less db "First number is less", 10, 0
    msg_equal db "Numbers are equal", 10, 0
    len_greater equ $ - msg_greater - 1
    len_less equ $ - msg_less - 1
    len_equal equ $ - msg_equal - 1

section .text
    global _start

_start:
    ; Load numbers into registers
    mov rax, [num1]         ; Load first number into RAX
    mov rbx, [num2]         ; Load second number into RBX

    ; Compare numbers
    cmp rax, rbx            ; Compare RAX and RBX
    jg .greater             ; Jump if RAX > RBX
    jl .less                ; Jump if RAX < RBX
    je .equal               ; Jump if RAX = RBX

    ; Default case (should not happen)
    jmp .exit

.greater:
    ; Print "First number is greater"
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg_greater    ; message
    mov rdx, len_greater    ; message length
    syscall
    jmp .exit

.less:
    ; Print "First number is less"
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg_less       ; message
    mov rdx, len_less       ; message length
    syscall
    jmp .exit

.equal:
    ; Print "Numbers are equal"
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg_equal      ; message
    mov rdx, len_equal      ; message length
    syscall

.exit:
    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
