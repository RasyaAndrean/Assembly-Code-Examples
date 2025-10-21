; recursion.asm - Recursive function implementation example
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    msg1 db "Factorial of 5 is: ", 0
    len1 equ $ - msg1 - 1
    msg2 db "Fibonacci of 10 is: ", 0
    len2 equ $ - msg2 - 1
    newline db 10, 0

section .bss
    result resq 1           ; Reserve space for result

section .text
    global _start

; Recursive factorial function
; Parameter: RDI = n
; Returns: RAX = n!
factorial:
    ; Base case: if n <= 1, return 1
    cmp rdi, 1
    jle .base_case

    ; Recursive case: n * factorial(n-1)
    push rdi                ; Save current n
    push rbx                ; Save RBX
    push r12                ; Save R12

    mov rbx, rdi            ; Save n in RBX
    dec rdi                 ; n-1
    call factorial          ; factorial(n-1)

    mul rbx                 ; RAX = RAX * RBX (n * factorial(n-1))

    pop r12                 ; Restore R12
    pop rbx                 ; Restore RBX
    pop rdi                 ; Restore n
    ret

.base_case:
    mov rax, 1              ; Return 1
    ret

; Recursive Fibonacci function
; Parameter: RDI = n
; Returns: RAX = Fibonacci(n)
fibonacci:
    ; Base cases: if n <= 1, return n
    cmp rdi, 1
    jle .base_case

    ; Recursive case: fibonacci(n-1) + fibonacci(n-2)
    push rdi                ; Save current n
    push rbx                ; Save RBX
    push r12                ; Save R12

    ; Calculate fibonacci(n-1)
    mov rbx, rdi            ; Save n in RBX
    dec rdi                 ; n-1
    call fibonacci          ; fibonacci(n-1)
    mov r12, rax            ; Save fibonacci(n-1) in R12

    ; Calculate fibonacci(n-2)
    mov rdi, rbx            ; Restore n
    sub rdi, 2              ; n-2
    call fibonacci          ; fibonacci(n-2)

    ; Add results: fibonacci(n-1) + fibonacci(n-2)
    add rax, r12            ; RAX = fibonacci(n-1) + fibonacci(n-2)

    pop r12                 ; Restore R12
    pop rbx                 ; Restore RBX
    pop rdi                 ; Restore n
    ret

.base_case:
    mov rax, rdi            ; Return n
    ret

; Function to convert integer to string
; Parameter: RDI = number, RSI = buffer address
; Returns: RAX = string length
int_to_string:
    push rbx
    push rcx
    push rdx
    push rdi
    push rsi

    mov rbx, 10             ; Divisor
    mov rcx, 0              ; Digit counter
    mov r8, rsi             ; Buffer pointer

    ; Handle zero case
    cmp rdi, 0
    jne .convert
    mov byte [r8], '0'
    mov rax, 1
    jmp .done

.convert:
    ; Handle negative numbers
    cmp rdi, 0
    jge .positive
    neg rdi
    mov byte [r8], '-'
    inc r8
    inc rcx

.positive:
    ; Convert number to digits
    cmp rdi, 0
    je .format
    xor rdx, rdx
    div rbx
    add dl, '0'             ; Convert to ASCII
    push rdx                ; Push digit onto stack
    inc rcx
    jmp .positive

.format:
    ; Format digits into string
    cmp rcx, 0
    je .done
    pop rax
    mov [r8], al
    inc r8
    dec rcx
    jmp .format

.done:
    mov byte [r8], 0        ; Null terminate
    sub r8, rsi             ; Calculate length
    mov rax, r8             ; Return length

    pop rsi
    pop rdi
    pop rdx
    pop rcx
    pop rbx
    ret

_start:
    ; Calculate factorial of 5
    mov rdi, 5
    call factorial
    mov [result], rax

    ; Print message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg1           ; message
    mov rdx, len1           ; message length
    syscall

    ; Convert result to string and print
    mov rdi, [result]
    mov rsi, result         ; Use result area as buffer
    add rsi, 8              ; Point after the stored result
    call int_to_string

    mov rdx, rax            ; Length of string
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, result         ; Buffer (after stored result)
    add rsi, 8
    syscall

    ; Print newline
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, newline        ; newline
    mov rdx, 1              ; length
    syscall

    ; Calculate Fibonacci of 10
    mov rdi, 10
    call fibonacci
    mov [result], rax

    ; Print message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg2           ; message
    mov rdx, len2           ; message length
    syscall

    ; Convert result to string and print
    mov rdi, [result]
    mov rsi, result         ; Use result area as buffer
    add rsi, 8              ; Point after the stored result
    call int_to_string

    mov rdx, rax            ; Length of string
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, result         ; Buffer (after stored result)
    add rsi, 8
    syscall

    ; Print newline
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, newline        ; newline
    mov rdx, 1              ; length
    syscall

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
