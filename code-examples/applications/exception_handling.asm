; exception_handling.asm - Exception handling and error recovery in assembly
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Note: This example demonstrates error handling concepts (Linux only)

section .data
    ; Messages
    start_msg db "Starting exception handling example...", 10, 0
    start_msg_len equ $ - start_msg - 1

    divide_by_zero_msg db "Error: Division by zero attempted!", 10, 0
    divide_by_zero_msg_len equ $ - divide_by_zero_msg - 1

    memory_access_msg db "Error: Invalid memory access!", 10, 0
    memory_access_msg_len equ $ - memory_access_msg - 1

    overflow_msg db "Error: Arithmetic overflow detected!", 10, 0
    overflow_msg_len equ $ - overflow_msg - 1

    success_msg db "Operation completed successfully", 10, 0
    success_msg_len equ $ - success_msg - 1

    recovery_msg db "Recovering from error...", 10, 0
    recovery_msg_len equ $ - recovery_msg - 1

    complete_msg db "Exception handling example completed!", 10, 0
    complete_msg_len equ $ - complete_msg - 1

    newline db 10, 0

    ; Test data
    dividend dq 100
    divisor dq 0            ; Will cause division by zero
    valid_divisor dq 5
    test_array times 10 dq 0
    array_size dq 10
    index dq 15             ; Will cause out of bounds access

section .bss
    result resq 1
    error_code resd 1

section .text
    global _start

; Function to print a string
; Parameters: RSI = string address, RDX = string length
print_string:
    push rax
    push rdi

    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    syscall

    pop rdi
    pop rax
    ret

; Function to print a number
; Parameter: RDI = number to print
print_number:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; Handle zero case
    cmp rdi, 0
    jne .convert
    mov byte [rsp], '0'
    mov rax, 1
    jmp .print

.convert:
    mov rax, rdi            ; Number to print
    mov rbx, 10             ; Divisor
    mov rcx, 0              ; Digit counter

.number_loop:
    cmp rax, 0
    je .format
    xor rdx, rdx
    div rbx
    add dl, '0'             ; Convert to ASCII
    push rdx                ; Push digit
    inc rcx
    jmp .number_loop

.format:
    cmp rcx, 0
    je .print_done
    pop rax
    mov [rsp], al
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    mov rdi, 1
    syscall
    dec rcx
    jmp .format

.print:
    mov rsi, rsp
    mov rdx, rax
    mov rax, 1
    mov rdi, 1
    syscall

.print_done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

; Safe division function with error handling
; Parameters: RDI = dividend, RSI = divisor
; Returns: RAX = result, RDX = error code (0 = success, 1 = division by zero)
safe_divide:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx

    ; Check for division by zero
    cmp rsi, 0
    je .division_by_zero

    ; Perform division
    mov rax, rdi            ; Dividend
    xor rdx, rdx            ; Clear RDX for division
    div rsi                 ; RAX = RDX:RAX / RSI

    ; Check for overflow (this is a simplified check)
    ; In practice, you would check OF flag after division
    mov rcx, rax            ; Save result
    mul rsi                 ; RDX:RAX = RAX * RSI
    cmp rax, rdi            ; Check if result matches dividend
    jne .overflow

    mov rax, rcx            ; Restore result
    mov rdx, 0              ; Success
    jmp .divide_done

.division_by_zero:
    mov rax, 0              ; Return 0
    mov rdx, 1              ; Error code: division by zero
    jmp .divide_done

.overflow:
    mov rax, 0              ; Return 0
    mov rdx, 2              ; Error code: overflow

.divide_done:
    pop rcx
    pop rbx
    pop rbp
    ret

; Safe array access function
; Parameters: RDI = array address, RSI = array size, RDX = index
; Returns: RAX = value at index, R8 = error code (0 = success, 1 = out of bounds)
safe_array_access:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx

    ; Check bounds
    cmp rdx, rsi            ; Compare index with array size
    jge .out_of_bounds
    cmp rdx, 0              ; Check for negative index
    jl .out_of_bounds

    ; Access array element
    mov rax, [rdi + rdx * 8] ; Load element (8 bytes per qword)
    mov r8, 0               ; Success
    jmp .access_done

.out_of_bounds:
    mov rax, 0              ; Return 0
    mov r8, 1               ; Error code: out of bounds

.access_done:
    pop rcx
    pop rbx
    pop rbp
    ret

; Error handler function
; Parameter: RDI = error code
handle_error:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx
    push rsi

    ; Print recovery message
    mov rsi, recovery_msg
    mov rdx, recovery_msg_len
    call print_string

    ; Handle different error codes
    cmp rdi, 1
    je .handle_division_by_zero
    cmp rdi, 2
    je .handle_overflow
    cmp rdi, 3
    je .handle_memory_access

.handle_division_by_zero:
    mov rsi, divide_by_zero_msg
    mov rdx, divide_by_zero_msg_len
    call print_string
    jmp .error_handled

.handle_overflow:
    mov rsi, overflow_msg
    mov rdx, overflow_msg_len
    call print_string
    jmp .error_handled

.handle_memory_access:
    mov rsi, memory_access_msg
    mov rdx, memory_access_msg_len
    call print_string
    jmp .error_handled

.error_handled:
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret

; Function to demonstrate graceful error recovery
graceful_recovery:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    push r8
    push r9
    push r10
    push r11

    ; Test division by zero
    mov rdi, [dividend]
    mov rsi, [divisor]      ; This is 0
    call safe_divide

    cmp rdx, 0              ; Check for error
    je .division_success

    ; Handle error
    mov rdi, rdx            ; Error code
    call handle_error
    mov qword [result], 0   ; Set default result
    jmp .continue_processing

.division_success:
    mov [result], rax       ; Store result
    mov rsi, success_msg
    mov rdx, success_msg_len
    call print_string

.continue_processing:
    ; Test valid division
    mov rdi, [dividend]
    mov rsi, [valid_divisor] ; This is 5
    call safe_divide

    cmp rdx, 0              ; Check for error
    je .valid_division_success

    ; Handle error
    mov rdi, rdx            ; Error code
    call handle_error
    mov qword [result], 0   ; Set default result
    jmp .array_test

.valid_division_success:
    mov [result], rax       ; Store result
    mov rsi, success_msg
    mov rdx, success_msg_len
    call print_string

    ; Print result
    mov rdi, [result]
    call print_number
    mov rsi, newline
    mov rdx, 1
    call print_string

.array_test:
    ; Test array access out of bounds
    mov rdi, test_array
    mov rsi, [array_size]
    mov rdx, [index]        ; This is 15, array size is 10
    call safe_array_access

    cmp r8, 0               ; Check for error
    je .array_access_success

    ; Handle error
    mov rdi, 3              ; Memory access error code
    call handle_error
    mov qword [result], 0   ; Set default result
    jmp .final_processing

.array_access_success:
    mov [result], rax       ; Store result
    mov rsi, success_msg
    mov rdx, success_msg_len
    call print_string

.final_processing:
    ; Continue with other operations...
    mov rsi, complete_msg
    mov rdx, complete_msg_len
    call print_string

    pop r11
    pop r10
    pop r9
    pop r8
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret

; Main function
_start:
    ; Print start message
    mov rsi, start_msg
    mov rdx, start_msg_len
    call print_string

    ; Demonstrate error handling and recovery
    call graceful_recovery

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
