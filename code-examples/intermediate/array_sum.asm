; array_sum.asm - Calculate sum of array elements
; Difficulty: Intermediate
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    array dq 10, 20, 30, 40, 50    ; Array of 5 qwords
    array_len equ 5                ; Length of array
    result dq 0                    ; Storage for result

section .text
    global _start

_start:
    ; Initialize registers
    mov rcx, array_len    ; Loop counter
    mov rsi, array        ; Array address
    xor rax, rax          ; Clear RAX (sum = 0)

.sum_loop:
    add rax, [rsi]        ; Add current element to sum
    add rsi, 8            ; Move to next qword (8 bytes)
    loop .sum_loop        ; Decrement RCX and jump if not zero

    ; Store result
    mov [result], rax     ; Save sum to memory

    ; Print result (simplified - just exit with result as exit code)
    mov rdi, rax          ; Exit code = sum
    mov rax, 60           ; syscall number (exit)
    syscall
