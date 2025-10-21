; testing_example.asm - Example of using the testing framework
; Difficulty: Intermediate
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

%include "utils/testing_framework.inc"

section .data
    test_string1 db "Hello, World!", 0
    test_string2 db "Hello, World!", 0
    test_string3 db "Hello, Assembly!", 0
    test_data1 db 1, 2, 3, 4, 5
    test_data2 db 1, 2, 3, 4, 5
    test_data3 db 5, 4, 3, 2, 1

section .bss
    result resq 1           ; Reserve space for result

section .text
    global _start

; Function to add two numbers
; Parameters: RDI = first number, RSI = second number
; Returns: RAX = sum
add_numbers:
    mov rax, rdi
    add rax, rsi
    ret

; Function to subtract two numbers
; Parameters: RDI = first number, RSI = second number
; Returns: RAX = difference
subtract_numbers:
    mov rax, rdi
    sub rax, rsi
    ret

; Function to copy memory
; Parameters: RDI = destination, RSI = source, RDX = length
copy_memory:
    push rdi
    push rsi
    push rdx

.copy_loop:
    cmp rdx, 0
    je .copy_done
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    dec rdx
    jmp .copy_loop

.copy_done:
    pop rdx
    pop rsi
    pop rdi
    ret

_start:
    ; Initialize testing framework
    TEST_INIT

    ; Test 1: Add numbers function
    mov rdi, 5
    mov rsi, 3
    call add_numbers
    TEST_ASSERT_EQ rax, 8, "add_numbers(5, 3) = 8"

    ; Test 2: Add numbers with zero
    mov rdi, 10
    mov rsi, 0
    call add_numbers
    TEST_ASSERT_EQ rax, 10, "add_numbers(10, 0) = 10"

    ; Test 3: Subtract numbers function
    mov rdi, 10
    mov rsi, 3
    call subtract_numbers
    TEST_ASSERT_EQ rax, 7, "subtract_numbers(10, 3) = 7"

    ; Test 4: Subtract equal numbers
    mov rdi, 5
    mov rsi, 5
    call subtract_numbers
    TEST_ASSERT_EQ rax, 0, "subtract_numbers(5, 5) = 0"

    ; Test 5: String equality
    TEST_ASSERT_STR_EQ test_string1, test_string2, 13, "string equality test"

    ; Test 6: String inequality
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    mov rsi, test_string1
    mov rdi, test_string3
    mov rcx, 13
    xor rax, rax

.compare_loop:
    cmp rcx, 0
    je .comparison_done
    mov bl, [rsi]
    mov bh, [rdi]
    cmp bl, bh
    jne .strings_differ
    inc rsi
    inc rdi
    dec rcx
    jmp .compare_loop

.strings_differ:
    mov rax, 1

.comparison_done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    cmp rax, 1
    je .string_not_equal
    ; If strings were equal, this test should fail
    TEST_ASSERT_ZERO 1, "string inequality test (should fail)"
    jmp .after_string_test
.string_not_equal:
    TEST_ASSERT_ZERO 0, "string inequality test (should pass)"
.after_string_test:

    ; Test 7: Memory equality
    TEST_ASSERT_MEM_EQ test_data1, test_data2, 5, "memory equality test"

    ; Test 8: Memory inequality
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    mov rsi, test_data1
    mov rdi, test_data3
    mov rcx, 5
    xor rax, rax

.mem_compare_loop:
    cmp rcx, 0
    je .mem_comparison_done
    mov bl, [rsi]
    mov bh, [rdi]
    cmp bl, bh
    jne .memory_differ
    inc rsi
    inc rdi
    dec rcx
    jmp .mem_compare_loop

.memory_differ:
    mov rax, 1

.mem_comparison_done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    cmp rax, 1
    je .memory_not_equal
    ; If memory was equal, this test should fail
    TEST_ASSERT_ZERO 1, "memory inequality test (should fail)"
    jmp .after_memory_test
.memory_not_equal:
    TEST_ASSERT_ZERO 0, "memory inequality test (should pass)"
.after_memory_test:

    ; Print test summary
    TEST_SUMMARY

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
