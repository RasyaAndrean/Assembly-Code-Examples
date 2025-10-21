; debugging_example.asm - Debugging techniques in assembly
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    ; Messages
    start_msg db "Starting debugging example...", 10, 0
    start_msg_len equ $ - start_msg - 1

    debug_enabled_msg db "Debug mode enabled", 10, 0
    debug_enabled_msg_len equ $ - debug_enabled_msg - 1

    function_call_msg db "Calling calculate_sum function...", 10, 0
    function_call_msg_len equ $ - function_call_msg - 1

    result_msg db "Result: ", 0
    result_msg_len equ $ - result_msg - 1

    debug_info_msg db "[DEBUG] ", 0
    debug_info_msg_len equ $ - debug_info_msg - 1

    register_state_msg db "Register states:", 10, 0
    register_state_msg_len equ $ - register_state_msg - 1

    array_processing_msg db "Processing array elements...", 10, 0
    array_processing_msg_len equ $ - array_processing_msg - 1

    element_msg db "  Element ", 0
    element_msg_len equ $ - element_msg - 1

    value_msg db " = ", 0
    value_msg_len equ $ - value_msg - 1

    sum_msg db "Running sum: ", 0
    sum_msg_len equ $ - sum_msg - 1

    complete_msg db "Debugging example completed!", 10, 0
    complete_msg_len equ $ - complete_msg - 1

    newline db 10, 0

    ; Data for debugging
    test_array dq 10, 20, 30, 40, 50
    array_size dq 5
    debug_flag dq 1          ; 1 = debug enabled, 0 = debug disabled

section .bss
    result resq 1
    temp_buffer resb 32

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

; Debug print function - only prints if debug is enabled
; Parameter: RSI = string address, RDX = string length
debug_print:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; Check if debug is enabled
    mov rax, [debug_flag]
    cmp rax, 1
    jne .debug_done

    ; Print debug prefix
    mov rsi, debug_info_msg
    mov rdx, debug_info_msg_len
    call print_string

    ; Print debug message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    syscall

.debug_done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

; Function to print register states (for debugging)
print_register_states:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; Check if debug is enabled
    mov rax, [debug_flag]
    cmp rax, 1
    jne .states_done

    ; Print register states message
    mov rsi, register_state_msg
    mov rdx, register_state_msg_len
    call print_string

    ; Print RAX
    mov rsi, temp_buffer
    mov byte [rsi], 'R'
    mov byte [rsi + 1], 'A'
    mov byte [rsi + 2], 'X'
    mov byte [rsi + 3], ':'
    mov byte [rsi + 4], ' '
    mov rdi, rax
    call print_number
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print RBX
    mov rsi, temp_buffer
    mov byte [rsi], 'R'
    mov byte [rsi + 1], 'B'
    mov byte [rsi + 2], 'X'
    mov byte [rsi + 3], ':'
    mov byte [rsi + 4], ' '
    mov rdi, rbx
    call print_number
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print RCX
    mov rsi, temp_buffer
    mov byte [rsi], 'R'
    mov byte [rsi + 1], 'C'
    mov byte [rsi + 2], 'X'
    mov byte [rsi + 3], ':'
    mov byte [rsi + 4], ' '
    mov rdi, rcx
    call print_number
    mov rsi, newline
    mov rdx, 1
    call print_string

.states_done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret

; Function to calculate sum of array elements
; Parameters: RDI = array address, RSI = array size
; Returns: RAX = sum
calculate_sum:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx
    push r8
    push r9
    push r10
    push r11

    ; Debug: Print function entry
    mov rsi, function_call_msg
    mov rdx, function_call_msg_len
    call debug_print

    ; Debug: Print register states
    call print_register_states

    mov rbx, rdi            ; Array address
    mov rcx, rsi            ; Array size
    xor rax, rax            ; Sum (initialize to 0)
    xor r8, r8              ; Index

.sum_loop:
    ; Debug: Print current element
    mov r9, [debug_flag]
    cmp r9, 1
    jne .skip_debug1

    mov rsi, element_msg
    mov rdx, element_msg_len
    call print_string

    mov rdi, r8
    call print_number

    mov rsi, value_msg
    mov rdx, value_msg_len
    call print_string

    mov r10, [rbx + r8 * 8]
    mov rdi, r10
    call print_number

    mov rsi, newline
    mov rdx, 1
    call print_string

    mov rsi, sum_msg
    mov rdx, sum_msg_len
    call print_string

    mov rdi, rax
    call print_number

    mov rsi, newline
    mov rdx, 1
    call print_string

.skip_debug1:
    ; Add current element to sum
    mov r9, [rbx + r8 * 8]
    add rax, r9

    ; Increment index
    inc r8

    ; Check loop condition
    cmp r8, rcx
    jl .sum_loop

    ; Debug: Print final result
    mov r9, [debug_flag]
    cmp r9, 1
    jne .skip_debug2

    mov rsi, result_msg
    mov rdx, result_msg_len
    call print_string

    mov rdi, rax
    call print_number

    mov rsi, newline
    mov rdx, 1
    call print_string

.skip_debug2:
    pop r11
    pop r10
    pop r9
    pop r8
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret

; Function to demonstrate breakpoint-like functionality
debug_breakpoint:
    push rbp
    mov rbp, rsp

    ; Check if debug is enabled
    mov rax, [debug_flag]
    cmp rax, 1
    jne .breakpoint_done

    ; Print breakpoint message
    mov rsi, temp_buffer
    mov byte [rsi], 'B'
    mov byte [rsi + 1], 'r'
    mov byte [rsi + 2], 'e'
    mov byte [rsi + 3], 'a'
    mov byte [rsi + 4], 'k'
    mov byte [rsi + 5], 'p'
    mov byte [rsi + 6], 'o'
    mov byte [rsi + 7], 'i'
    mov byte [rsi + 8], 'n'
    mov byte [rsi + 9], 't'
    mov byte [rsi + 10], ' '
    mov byte [rsi + 11], 'h'
    mov byte [rsi + 12], 'i'
    mov byte [rsi + 13], 't'
    mov byte [rsi + 14], '!'
    mov byte [rsi + 15], 10
    mov rdx, 16
    call print_string

.breakpoint_done:
    pop rbp
    ret

; Main function
_start:
    ; Print start message
    mov rsi, start_msg
    mov rdx, start_msg_len
    call print_string

    ; Check if debug is enabled
    mov rax, [debug_flag]
    cmp rax, 1
    jne .skip_debug_enabled

    mov rsi, debug_enabled_msg
    mov rdx, debug_enabled_msg_len
    call print_string

.skip_debug_enabled:
    ; Call breakpoint for demonstration
    call debug_breakpoint

    ; Print array processing message
    mov rsi, array_processing_msg
    mov rdx, array_processing_msg_len
    call print_string

    ; Calculate sum of array elements
    mov rdi, test_array
    mov rsi, [array_size]
    call calculate_sum

    ; Store result
    mov [result], rax

    ; Print final result
    mov rsi, result_msg
    mov rdx, result_msg_len
    call print_string

    mov rdi, [result]
    call print_number

    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print completion message
    mov rsi, complete_msg
    mov rdx, complete_msg_len
    call print_string

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
