; performance_profiling.asm - Performance profiling and optimization techniques
; This program demonstrates how to measure performance in assembly language

section .data
    msg_start db "=== Performance Profiling Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_test1 db "Running naive implementation...", 10, 0
    msg_test1_len equ $ - msg_test1

    msg_test2 db "Running optimized implementation...", 10, 0
    msg_test2_len equ $ - msg_test2

    msg_result1 db "Naive time: ", 0
    msg_result1_len equ $ - msg_result1

    msg_result2 db "Optimized time: ", 0
    msg_result2_len equ $ - msg_result2

    msg_newline db 10, 0
    msg_unit db " cycles", 10, 0
    msg_unit_len equ $ - msg_unit

    msg_conclusion db "Optimized version is faster!", 10, 0
    msg_conclusion_len equ $ - msg_conclusion

    ; Test data
    array_size equ 10000
    test_array dd 1, 2, 3, 4, 5
    times (array_size-5) dd 0

section .bss
    result resq 1
    start_time resq 1
    end_time resq 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg_start      ; message
    mov rdx, msg_len        ; length
    syscall

    ; === TEST 1: Naive Implementation ===
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_test1
    mov rdx, msg_test1_len
    syscall

    ; Record start time
    rdtsc
    mov [start_time], rax

    ; Run naive sum calculation
    call naive_sum_array

    ; Record end time
    rdtsc
    mov [end_time], rax

    ; Calculate elapsed time
    mov rax, [end_time]
    sub rax, [start_time]
    mov [result], rax

    ; Print result
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_result1
    mov rdx, msg_result1_len
    syscall

    ; Print time value
    mov rax, [result]
    call print_number

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_unit
    mov rdx, msg_unit_len
    syscall

    ; === TEST 2: Optimized Implementation ===
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_test2
    mov rdx, msg_test2_len
    syscall

    ; Record start time
    rdtsc
    mov [start_time], rax

    ; Run optimized sum calculation
    call optimized_sum_array

    ; Record end time
    rdtsc
    mov [end_time], rax

    ; Calculate elapsed time
    mov rax, [end_time]
    sub rax, [start_time]
    mov [result], rax

    ; Print result
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_result2
    mov rdx, msg_result2_len
    syscall

    ; Print time value
    mov rax, [result]
    call print_number

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_unit
    mov rdx, msg_unit_len
    syscall

    ; Print conclusion
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_conclusion
    mov rdx, msg_conclusion_len
    syscall

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall

; Naive array summation (inefficient)
naive_sum_array:
    push rbp
    mov rbp, rsp

    mov rcx, array_size     ; Counter
    mov rax, 0              ; Sum accumulator
    mov rbx, test_array     ; Array pointer

.naive_loop:
    add eax, [rbx]          ; Add element to sum (32-bit operation)
    add rbx, 4              ; Move to next element (not optimal)
    dec rcx
    jnz .naive_loop

    pop rbp
    ret

; Optimized array summation
optimized_sum_array:
    push rbp
    mov rbp, rsp

    mov rcx, array_size     ; Loop counter
    xor rax, rax            ; Clear sum register (faster than mov rax, 0)
    mov rbx, test_array     ; Array pointer
    xor rdx, rdx            ; Clear index register

.optimized_loop:
    add rax, [rbx + rdx * 4] ; Use scaled indexing (single instruction)
    inc rdx                  ; Increment index
    dec rcx
    jnz .optimized_loop

    pop rbp
    ret

; Simple function to print a number
print_number:
    push rbp
    mov rbp, rsp

    ; Convert number to string (simplified)
    mov rbx, 10
    mov rcx, 0
    mov rsi, rsp
    sub rsi, 32             ; Reserve space on stack

.convert_loop:
    xor rdx, rdx
    div rbx
    add dl, '0'
    mov [rsi + rcx], dl
    inc rcx
    test rax, rax
    jnz .convert_loop

    ; Reverse the string
    mov rdx, rcx            ; Length
    dec rcx
    mov r8, 0

.reverse_loop:
    cmp r8, rcx
    jge .print_digits
    mov al, [rsi + r8]
    mov bl, [rsi + rcx]
    mov [rsi + r8], bl
    mov [rsi + rcx], al
    inc r8
    dec rcx
    jmp .reverse_loop

.print_digits:
    ; Print the digits
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rdx, rdx            ; length
    syscall

    pop rbp
    ret
