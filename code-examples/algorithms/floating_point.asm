; floating_point.asm - Floating point operations example
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    num1 dq 3.141592653589793   ; Double precision floating point number
    num2 dq 2.718281828459045   ; Another double precision number
    result dq 0.0               ; Storage for result
    format db "Result: %f", 10, 0  ; Format string for output (for linking with C)

section .text
    global _start

; Function to add two double precision floating point numbers
; Parameters: XMM0 = first number, XMM1 = second number
; Returns: XMM0 = sum
fp_add:
    addsd xmm0, xmm1      ; Add double precision floating point numbers
    ret

; Function to multiply two double precision floating point numbers
; Parameters: XMM0 = first number, XMM1 = second number
; Returns: XMM0 = product
fp_mul:
    mulsd xmm0, xmm1      ; Multiply double precision floating point numbers
    ret

; Function to divide two double precision floating point numbers
; Parameters: XMM0 = dividend, XMM1 = divisor
; Returns: XMM0 = quotient
fp_div:
    divsd xmm0, xmm1      ; Divide double precision floating point numbers
    ret

_start:
    ; Load numbers into XMM registers
    movsd xmm0, [num1]    ; Load first number into XMM0
    movsd xmm1, [num2]    ; Load second number into XMM1

    ; Perform addition
    call fp_add           ; XMM0 = XMM0 + XMM1

    ; Store result
    movsd [result], xmm0  ; Store result in memory

    ; For a complete program that prints the result, we would need to link with C library
    ; or implement system calls to convert floating point to string

    ; Exit program
    mov rax, 60           ; sys_exit
    mov rdi, 0            ; exit status
    syscall
