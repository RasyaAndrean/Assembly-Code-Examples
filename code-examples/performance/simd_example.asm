; simd_example.asm - SIMD (Single Instruction, Multiple Data) example in assembly
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    ; Messages
    start_msg db "Starting SIMD example...", 10, 0
    start_msg_len equ $ - start_msg - 1

    sse_msg db "SSE Instructions Demo", 10, 0
    sse_msg_len equ $ - sse_msg - 1

    avx_msg db "AVX Instructions Demo", 10, 0
    avx_msg_len equ $ - avx_msg - 1

    result_msg db "Result: ", 0
    result_msg_len equ $ - result_msg - 1

    complete_msg db "SIMD example completed!", 10, 0
    complete_msg_len equ $ - complete_msg - 1

    newline db 10, 0

    ; Data arrays for SIMD operations
    array1 dd 1.0, 2.0, 3.0, 4.0        ; 4 single-precision floats
    array2 dd 5.0, 6.0, 7.0, 8.0        ; 4 single-precision floats
    array3 dq 1.0, 2.0, 3.0, 4.0        ; 4 double-precision floats
    array4 dq 5.0, 6.0, 7.0, 8.0        ; 4 double-precision floats

    ; Result arrays
    sse_result times 4 dd 0             ; 4 single-precision results
    avx_result times 8 dd 0             ; 8 single-precision results
    avx_double_result times 4 dq 0      ; 4 double-precision results

    ; Integer arrays for integer SIMD
    int_array1 dd 10, 20, 30, 40        ; 4 32-bit integers
    int_array2 dd 5, 15, 25, 35         ; 4 32-bit integers
    int_result times 4 dd 0             ; 4 32-bit integer results

section .bss
    ; Additional space if needed
    temp_buffer resb 256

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

; Function to print a floating-point number
; Parameter: XMM0 = number to print
print_float:
    ; This is a simplified version - in practice, you'd convert to string
    ; For this example, we'll just print a placeholder
    push rax
    push rdi
    push rsi
    push rdx

    mov rsi, result_msg
    mov rdx, result_msg_len
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    pop rdx
    pop rsi
    pop rdi
    pop rax
    ret

; Function to print an integer
; Parameter: RDI = integer to print
print_integer:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; Convert integer to string
    mov rax, rdi
    mov rbx, 10
    mov rcx, 0

.convert_loop:
    cmp rax, 0
    je .print_digits
    xor rdx, rdx
    div rbx
    add dl, '0'
    push rdx
    inc rcx
    jmp .convert_loop

.print_digits:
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
    jmp .print_digits

.print_done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

; SSE Example - Single Precision Floating Point
sse_example:
    push rbp
    mov rbp, rsp

    ; Print SSE message
    mov rsi, sse_msg
    mov rdx, sse_msg_len
    call print_string

    ; Load arrays into XMM registers
    movups xmm0, [array1]       ; Load 4 floats from array1
    movups xmm1, [array2]       ; Load 4 floats from array2

    ; Perform parallel addition
    addps xmm0, xmm1            ; Add 4 pairs of floats in parallel

    ; Store result
    movups [sse_result], xmm0   ; Store 4 results

    ; Print some results (simplified)
    mov rdi, [sse_result]       ; First result
    call print_integer

    mov rsi, newline
    mov rdx, 1
    call print_string

    pop rbp
    ret

; AVX Example - Single Precision Floating Point
avx_example:
    push rbp
    mov rbp, rsp

    ; Print AVX message
    mov rsi, avx_msg
    mov rdx, avx_msg_len
    call print_string

    ; For AVX, we would use 256-bit registers (YMM)
    ; This requires AVX support which may not be available on all systems
    ; For compatibility, we'll use SSE instructions but demonstrate the concept

    ; Load arrays into XMM registers (first 4 elements)
    movups xmm0, [array1]       ; Load 4 floats from array1
    movups xmm1, [array2]       ; Load 4 floats from array2

    ; Perform parallel multiplication
    mulps xmm0, xmm1            ; Multiply 4 pairs of floats in parallel

    ; Store result
    movups [avx_result], xmm0   ; Store 4 results

    ; Print some results (simplified)
    mov rdi, [avx_result]       ; First result
    call print_integer

    mov rsi, newline
    mov rdx, 1
    call print_string

    pop rbp
    ret

; AVX Double Precision Example
avx_double_example:
    push rbp
    mov rbp, rsp

    ; Load arrays into XMM registers (double precision)
    movupd xmm0, [array3]       ; Load 2 doubles from array3
    movupd xmm1, [array4]       ; Load 2 doubles from array4

    ; Perform parallel addition
    addpd xmm0, xmm1            ; Add 2 pairs of doubles in parallel

    ; Store result
    movupd [avx_double_result], xmm0  ; Store 2 results

    ; Print some results (simplified)
    mov rdi, [avx_double_result]      ; First result
    call print_integer

    mov rsi, newline
    mov rdx, 1
    call print_string

    pop rbp
    ret

; Integer SIMD Example
integer_simd_example:
    push rbp
    mov rbp, rsp

    ; Load integer arrays into XMM registers
    movdqu xmm0, [int_array1]   ; Load 4 integers from int_array1
    movdqu xmm1, [int_array2]   ; Load 4 integers from int_array2

    ; Perform parallel addition
    paddd xmm0, xmm1            ; Add 4 pairs of 32-bit integers in parallel

    ; Store result
    movdqu [int_result], xmm0   ; Store 4 results

    ; Print some results
    mov rdi, [int_result]       ; First result
    call print_integer

    mov rsi, newline
    mov rdx, 1
    call print_string

    pop rbp
    ret

; Main function
_start:
    ; Print start message
    mov rsi, start_msg
    mov rdx, start_msg_len
    call print_string

    ; Run SSE example
    call sse_example

    ; Run AVX example
    call avx_example

    ; Run AVX double precision example
    call avx_double_example

    ; Run integer SIMD example
    call integer_simd_example

    ; Print completion message
    mov rsi, complete_msg
    mov rdx, complete_msg_len
    call print_string

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
