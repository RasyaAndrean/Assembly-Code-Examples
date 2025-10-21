; arithmetic.asm - Basic arithmetic operations example
; Difficulty: Beginner
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    num1 dq 100             ; First number
    num2 dq 25              ; Second number
    result dq 0             ; Storage for result

    ; Messages for output
    add_msg db "Addition: ", 0
    add_len equ $ - add_msg - 1

    sub_msg db "Subtraction: ", 0
    sub_len equ $ - sub_msg - 1

    mul_msg db "Multiplication: ", 0
    mul_len equ $ - mul_msg - 1

    div_msg db "Division: ", 0
    div_len equ $ - div_msg - 1

    newline db 10, 0        ; Newline character

section .text
    global _start

; Function to print a string
; Parameters: RSI = string address, RDX = string length
print_string:
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    syscall
    ret

; Function to print a number
; Parameter: RDI = number to print
print_number:
    ; Convert number to string
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    mov rax, rdi            ; Number to print
    mov rbx, 10             ; Divisor
    mov rcx, 0              ; Digit counter

    ; Handle zero case
    cmp rax, 0
    jne .convert
    mov byte [rsp], '0'
    inc rcx
    jmp .print

.convert:
    ; Handle negative numbers
    cmp rax, 0
    jge .positive
    neg rax
    push rax
    mov rsi, minus_sign
    mov rdx, 1
    call print_string
    pop rax

.positive:
    ; Convert number to digits
    cmp rax, 0
    je .print
    xor rdx, rdx
    div rbx
    add dl, '0'             ; Convert to ASCII
    push rdx                ; Push digit onto stack
    inc rcx
    jmp .positive

.print:
    ; Print digits
    cmp rcx, 0
    je .done
    pop rax
    mov [rsp], al
    mov rsi, rsp
    mov rdx, 1
    call print_string
    dec rcx
    jmp .print

.done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

section .data
    minus_sign db '-'

section .text
_start:
    ; Print addition message
    mov rsi, add_msg
    mov rdx, add_len
    call print_string

    ; Perform addition: num1 + num2
    mov rax, [num1]
    add rax, [num2]
    mov [result], rax

    ; Print result
    mov rdi, [result]
    call print_number

    ; Print newline
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print subtraction message
    mov rsi, sub_msg
    mov rdx, sub_len
    call print_string

    ; Perform subtraction: num1 - num2
    mov rax, [num1]
    sub rax, [num2]
    mov [result], rax

    ; Print result
    mov rdi, [result]
    call print_number

    ; Print newline
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print multiplication message
    mov rsi, mul_msg
    mov rdx, mul_len
    call print_string

    ; Perform multiplication: num1 * num2
    mov rax, [num1]
    mov rbx, [num2]
    mul rbx                 ; RDX:RAX = RAX * RBX
    mov [result], rax       ; Store lower 64 bits

    ; Print result
    mov rdi, [result]
    call print_number

    ; Print newline
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print division message
    mov rsi, div_msg
    mov rdx, div_len
    call print_string

    ; Perform division: num1 / num2
    mov rax, [num1]
    mov rbx, [num2]
    xor rdx, rdx            ; Clear RDX for division
    div rbx                 ; RAX = RDX:RAX / RBX
    mov [result], rax

    ; Print result
    mov rdi, [result]
    call print_number

    ; Print newline
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
