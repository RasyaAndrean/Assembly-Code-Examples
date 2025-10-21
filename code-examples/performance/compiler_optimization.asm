; compiler_optimization.asm - Compiler optimization techniques in assembly
; This program demonstrates how compilers optimize code and how to write optimized assembly

section .data
    msg_start db "=== Compiler Optimization Techniques Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_loop db "Demonstrating loop optimization...", 10, 0
    msg_loop_len equ $ - msg_loop

    msg_branch db "Demonstrating branch optimization...", 10, 0
    msg_branch_len equ $ - msg_branch

    msg_math db "Demonstrating mathematical optimization...", 10, 0
    msg_math_len equ $ - msg_math

    msg_vector db "Demonstrating vectorization...", 10, 0
    msg_vector_len equ $ - msg_vector

    msg_inline db "Demonstrating function inlining...", 10, 0
    msg_inline_len equ $ - msg_inline

    msg_done db "Compiler optimization techniques completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Test data arrays
    array_a dd 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    array_b dd 10, 9, 8, 7, 6, 5, 4, 3, 2, 1
    array_c times 10 dd 0

    ; Constants
    array_size equ 10
    constant_value equ 42

section .bss
    result resd 1
    optimized_result resd 1
    unoptimized_result resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    mov rsi, msg_start          ; message
    mov rdx, msg_len            ; length
    syscall

    ; Loop optimization
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_loop
    mov rdx, msg_loop_len
    syscall

    call loop_optimization

    ; Branch optimization
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_branch
    mov rdx, msg_branch_len
    syscall

    call branch_optimization

    ; Mathematical optimization
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_math
    mov rdx, msg_math_len
    syscall

    call math_optimization

    ; Vectorization
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_vector
    mov rdx, msg_vector_len
    syscall

    call vectorization_demo

    ; Function inlining
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_inline
    mov rdx, msg_inline_len
    syscall

    call function_inlining

    ; Completion message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_done
    mov rdx, msg_done_len
    syscall

    ; Exit program
    mov rax, 60                 ; sys_exit
    mov rdi, 0                  ; exit status
    syscall

; Loop optimization examples
loop_optimization:
    push rbp
    mov rbp, rsp

    ; Unoptimized loop (naive implementation)
    mov rcx, array_size         ; Loop counter
    mov rsi, array_a            ; Source array
    mov rdi, array_c            ; Destination array
    xor eax, eax                ; Sum accumulator

.unoptimized_loop:
    ; Load value
    mov ebx, [rsi]

    ; Add to sum
    add eax, ebx

    ; Store in destination
    mov [rdi], ebx

    ; Advance pointers
    add rsi, 4
    add rdi, 4

    ; Decrement counter
    dec rcx
    jnz .unoptimized_loop

    mov [unoptimized_result], eax

    ; Optimized loop (using loop unrolling and pointer arithmetic)
    mov rcx, array_size         ; Loop counter
    mov rsi, array_a            ; Source array
    mov rdi, array_c            ; Destination array (offset by 40 bytes)
    add rdi, 40
    xor eax, eax                ; Sum accumulator

.optimized_loop:
    ; Process 2 elements per iteration (loop unrolling)
    ; First element
    mov ebx, [rsi]
    add eax, ebx
    mov [rdi], ebx

    ; Second element
    mov ebx, [rsi + 4]
    add eax, ebx
    mov [rdi + 4], ebx

    ; Advance pointers by 8 bytes (2 elements)
    add rsi, 8
    add rdi, 8

    ; Decrement counter by 2
    sub rcx, 2
    jg .optimized_loop          ; Continue if greater than 0

    mov [optimized_result], eax

    pop rbp
    ret

; Branch optimization examples
branch_optimization:
    push rbp
    mov rbp, rsp

    ; Unoptimized branching (multiple conditions)
    mov eax, [array_a]          ; Get first element
    mov ebx, [array_b]          ; Get first element of second array

    ; Multiple branching without optimization
    cmp eax, 5
    jl .small_value
    cmp eax, 10
    jl .medium_value
    jmp .large_value

.small_value:
    mov ecx, 1
    jmp .branch_done

.medium_value:
    mov ecx, 2
    jmp .branch_done

.large_value:
    mov ecx, 3

.branch_done:
    mov [result], ecx

    ; Optimized branching (using conditional moves)
    mov eax, [array_a + 4]      ; Get second element
    mov ebx, [array_b + 4]      ; Get second element of second array

    ; Use conditional moves to eliminate branches
    mov ecx, 0                  ; Default value

    cmp eax, 5
    cmovl ecx, dword 1          ; Set to 1 if eax < 5

    cmp eax, 10
    cmovl ecx, dword 2          ; Set to 2 if eax < 10

    ; If neither condition is met, ecx remains 0
    ; For this demo, we'll assume values >= 10 get value 3
    cmp eax, 9
    cmovg ecx, dword 3          ; Set to 3 if eax > 9

    mov [result], ecx

    pop rbp
    ret

; Mathematical optimization examples
math_optimization:
    push rbp
    mov rbp, rsp

    ; Unoptimized mathematical operations
    mov eax, 100
    mov ebx, 8

    ; Multiply by power of 2 using multiplication (unoptimized)
    mul ebx                     ; eax = eax * ebx
    mov [unoptimized_result], eax

    ; Optimized: Multiply by power of 2 using shift
    mov eax, 100
    shl eax, 3                  ; eax = eax << 3 (equivalent to * 8)
    mov [optimized_result], eax

    ; Division optimization
    mov eax, 100
    mov ebx, 8

    ; Unoptimized division
    xor edx, edx                ; Clear remainder
    div ebx                     ; eax = eax / ebx
    mov [unoptimized_result], eax

    ; Optimized: Division by power of 2 using shift
    mov eax, 100
    shr eax, 3                  ; eax = eax >> 3 (equivalent to / 8)
    mov [optimized_result], eax

    pop rbp
    ret

; Vectorization demo (SIMD-like operations)
vectorization_demo:
    push rbp
    mov rbp, rsp

    ; Process arrays using wider registers (SIMD-like)
    mov rsi, array_a            ; First array
    mov rdi, array_b            ; Second array
    mov r8, array_c             ; Result array
    mov rcx, array_size         ; Element count

    ; Process 2 elements at a time using 64-bit registers
.vector_loop:
    ; Load 2 32-bit values from each array
    mov eax, [rsi]              ; First element from array_a
    mov ebx, [rsi + 4]          ; Second element from array_a
    mov edx, [rdi]              ; First element from array_b
    mov edi, [rdi + 4]          ; Second element from array_b

    ; Pack into 64-bit registers for parallel processing
    shl rax, 32                 ; Shift first element to upper 32 bits
    or rax, rbx                 ; Combine both elements

    shl rdx, 32                 ; Shift first element to upper 32 bits
    or rdx, rdi                 ; Combine both elements

    ; Perform parallel addition (simplified)
    add rax, rdx

    ; Extract results and store
    mov rbx, rax                ; Copy result
    shr rbx, 32                 ; Extract upper 32 bits
    mov [r8], ebx               ; Store first result
    mov [r8 + 4], eax           ; Store second result (lower 32 bits)

    ; Advance pointers
    add rsi, 8
    add rdi, 8
    add r8, 8

    ; Decrement counter by 2
    sub rcx, 2
    jg .vector_loop

    pop rbp
    ret

; Function inlining example
function_inlining:
    push rbp
    mov rbp, rsp

    ; Simulate function call that would be inlined
    mov eax, 5
    mov ebx, 10
    call add_function           ; This would normally be inlined by compiler

    ; Simulate inlined version (what compiler would generate)
    mov ecx, 5
    mov edx, 10
    add ecx, edx                ; Inlined function body

    mov [result], eax           ; Result from function call
    mov [optimized_result], ecx ; Result from inlined version

    pop rbp
    ret

; Simple function that would be inlined
add_function:
    add eax, ebx
    ret
