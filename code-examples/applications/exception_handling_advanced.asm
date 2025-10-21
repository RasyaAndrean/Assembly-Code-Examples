; exception_handling_advanced.asm - Advanced exception handling and error recovery
; This program demonstrates sophisticated error handling techniques in assembly

section .data
    msg_start db "=== Advanced Exception Handling Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_divide_test db "Testing divide by zero exception...", 10, 0
    msg_divide_test_len equ $ - msg_divide_test

    msg_memory_test db "Testing memory access violation...", 10, 0
    msg_memory_test_len equ $ - msg_memory_test

    msg_arithmetic_test db "Testing arithmetic overflow...", 10, 0
    msg_arithmetic_test_len equ $ - msg_arithmetic_test

    msg_success db "Operation completed successfully", 10, 0
    msg_success_len equ $ - msg_success

    msg_error db "Error occurred: ", 0
    msg_error_len equ $ - msg_error

    msg_divide_error db "Division by zero detected", 10, 0
    msg_divide_error_len equ $ - msg_divide_error

    msg_memory_error db "Memory access violation detected", 10, 0
    msg_memory_error_len equ $ - msg_memory_error

    msg_overflow_error db "Arithmetic overflow detected", 10, 0
    msg_overflow_error_len equ $ - msg_overflow_error

    msg_recovery db "Recovering from error...", 10, 0
    msg_recovery_len equ $ - msg_recovery

    msg_final db "All tests completed with proper error handling", 10, 0
    msg_final_len equ $ - msg_final

    ; Test data
    dividend dq 100
    divisor dq 0
    test_array dd 1, 2, 3, 4, 5

section .bss
    result resq 1
    error_code resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    mov rsi, msg_start          ; message
    mov rdx, msg_len            ; length
    syscall

    ; Test 1: Divide by zero handling
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_divide_test
    mov rdx, msg_divide_test_len
    syscall

    call test_divide_by_zero

    ; Test 2: Memory access violation handling
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_memory_test
    mov rdx, msg_memory_test_len
    syscall

    call test_memory_violation

    ; Test 3: Arithmetic overflow handling
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_arithmetic_test
    mov rdx, msg_arithmetic_test_len
    syscall

    call test_arithmetic_overflow

    ; Print final message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_final
    mov rdx, msg_final_len
    syscall

    ; Exit program
    mov rax, 60                 ; sys_exit
    mov rdi, 0                  ; exit status
    syscall

; Test divide by zero with error handling
test_divide_by_zero:
    push rbp
    mov rbp, rsp

    ; Set up error handling
    mov dword [error_code], 0

    ; Attempt division
    mov rax, [dividend]
    mov rbx, [divisor]

    ; Check for divide by zero
    test rbx, rbx
    jz .divide_error

    xor rdx, rdx                ; Clear remainder
    div rbx                     ; Perform division
    mov [result], rax
    jmp .success

.divide_error:
    mov dword [error_code], 1
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_divide_error
    mov rdx, msg_divide_error_len
    syscall
    call error_recovery
    jmp .done

.success:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_success
    mov rdx, msg_success_len
    syscall

.done:
    pop rbp
    ret

; Test memory access violation handling
test_memory_violation:
    push rbp
    mov rbp, rsp

    ; Set up error handling
    mov dword [error_code], 0

    ; Attempt to access memory (simulated)
    mov rax, test_array
    mov rbx, 1000               ; Large offset to cause violation

    ; In a real system, this would trigger a segmentation fault
    ; For this demo, we'll simulate the check
    cmp rbx, 100                ; Arbitrary limit for demo
    jg .memory_error

    ; Safe access
    mov ecx, [rax + rbx]
    jmp .success

.memory_error:
    mov dword [error_code], 2
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_memory_error
    mov rdx, msg_memory_error_len
    syscall
    call error_recovery
    jmp .done

.success:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_success
    mov rdx, msg_success_len
    syscall

.done:
    pop rbp
    ret

; Test arithmetic overflow handling
test_arithmetic_overflow:
    push rbp
    mov rbp, rsp

    ; Set up error handling
    mov dword [error_code], 0

    ; Perform operation that might overflow
    mov rax, 0x7FFFFFFFFFFFFFFF ; Large positive number
    add rax, 1                  ; This will cause overflow

    ; Check overflow flag
    jo .overflow_error          ; Jump if overflow

    mov [result], rax
    jmp .success

.overflow_error:
    mov dword [error_code], 3
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_overflow_error
    mov rdx, msg_overflow_error_len
    syscall
    call error_recovery
    jmp .done

.success:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_success
    mov rdx, msg_success_len
    syscall

.done:
    pop rbp
    ret

; Generic error recovery routine
error_recovery:
    push rbp
    mov rbp, rsp

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_recovery
    mov rdx, msg_recovery_len
    syscall

    ; In a real system, this would:
    ; 1. Log the error
    ; 2. Clean up resources
    ; 3. Restore system state
    ; 4. Possibly restart the operation

    ; For this demo, we just continue execution
    pop rbp
    ret
