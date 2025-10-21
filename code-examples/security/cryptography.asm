; cryptography.asm - Cryptographic operations in assembly
; This program demonstrates basic cryptographic algorithms implemented in assembly

section .data
    msg_start db "=== Cryptography in Assembly Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_xor db "Performing XOR encryption...", 10, 0
    msg_xor_len equ $ - msg_xor

    msg_aes db "Performing AES-like operations...", 10, 0
    msg_aes_len equ $ - msg_aes

    msg_hash db "Performing simple hash function...", 10, 0
    msg_hash_len equ $ - msg_hash

    msg_random db "Generating pseudo-random numbers...", 10, 0
    msg_random_len equ $ - msg_random

    msg_done db "Cryptography operations completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Test data
    plaintext db "Hello, Assembly World!", 0
    plaintext_len equ $ - plaintext - 1

    key db "SECRET123", 0
    key_len equ $ - key - 1

    ciphertext times 256 db 0

    ; AES S-box (simplified for demo)
    sbox db 0x63, 0x7C, 0x77, 0x7B, 0xF2, 0x6B, 0x6F, 0xC5
    db 0x30, 0x01, 0x67, 0x2B, 0xFE, 0xD7, 0xAB, 0x76
    db 0xCA, 0x82, 0xC9, 0x7D, 0xFA, 0x59, 0x47, 0xF0
    db 0xAD, 0xD4, 0xA2, 0xAF, 0x9C, 0xA4, 0x72, 0xC0

section .bss
    encrypted resb 256
    decrypted resb 256
    hash_value resd 1
    random_seed resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg_start      ; message
    mov rdx, msg_len        ; length
    syscall

    ; XOR encryption
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_xor
    mov rdx, msg_xor_len
    syscall

    call xor_encryption

    ; AES-like operations
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_aes
    mov rdx, msg_aes_len
    syscall

    call aes_operations

    ; Simple hash function
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_hash
    mov rdx, msg_hash_len
    syscall

    call simple_hash

    ; Random number generation
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_random
    mov rdx, msg_random_len
    syscall

    call pseudo_random

    ; Completion message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_done
    mov rdx, msg_done_len
    syscall

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall

; XOR encryption/decryption
xor_encryption:
    push rbp
    mov rbp, rsp

    ; XOR each byte of plaintext with key
    mov rsi, plaintext      ; Source (plaintext)
    mov rdi, encrypted      ; Destination (ciphertext)
    mov rcx, plaintext_len  ; Length
    mov rbx, 0              ; Key index

.xor_loop:
    ; Get plaintext byte
    mov al, [rsi]

    ; Get key byte (cycling through key)
    movzx edx, byte [key + rbx]

    ; XOR operation
    xor al, dl

    ; Store encrypted byte
    mov [rdi], al

    ; Advance pointers
    inc rsi
    inc rdi

    ; Update key index
    inc rbx
    cmp rbx, key_len
    jl .no_key_reset
    xor rbx, rbx            ; Reset key index

.no_key_reset:
    ; Decrement counter
    dec rcx
    jnz .xor_loop

    pop rbp
    ret

; AES-like operations (simplified)
aes_operations:
    push rbp
    mov rbp, rsp

    ; Perform simple substitution using S-box
    mov rsi, encrypted      ; Source
    mov rdi, decrypted      ; Destination
    mov rcx, plaintext_len  ; Length

.substitute_loop:
    ; Get byte
    mov al, [rsi]

    ; Use lower 4 bits as S-box index (simplified)
    and al, 0x0F

    ; Look up in S-box
    movzx eax, byte [sbox + rax]

    ; Store result
    mov [rdi], al

    ; Advance pointers
    inc rsi
    inc rdi

    ; Decrement counter
    dec rcx
    jnz .substitute_loop

    pop rbp
    ret

; Simple hash function
simple_hash:
    push rbp
    mov rbp, rsp

    ; Simple hash: sum all bytes and multiply by primes
    mov rsi, plaintext      ; Source
    mov rcx, plaintext_len  ; Length
    xor eax, eax            ; Hash accumulator

.hash_loop:
    ; Get byte
    movzx ebx, byte [rsi]

    ; Add to hash
    add eax, ebx

    ; Multiply by prime (simple mixing)
    imul eax, 31

    ; Advance pointer
    inc rsi

    ; Decrement counter
    dec rcx
    jnz .hash_loop

    ; Store hash value
    mov [hash_value], eax

    pop rbp
    ret

; Pseudo-random number generation
pseudo_random:
    push rbp
    mov rbp, rsp

    ; Simple linear congruential generator
    ; X(n+1) = (a * X(n) + c) mod m
    ; a = 1664525, c = 1013904223, m = 2^32

    ; Initialize seed (using current time would be better)
    mov dword [random_seed], 12345

    ; Generate 10 random numbers
    mov rcx, 10

.random_loop:
    ; Load current seed
    mov eax, [random_seed]

    ; Apply LCG formula
    imul eax, 1664525
    add eax, 1013904223

    ; Store new seed
    mov [random_seed], eax

    ; Use lower 8 bits as random byte
    and eax, 0xFF

    ; Store in decrypted buffer as demo output
    mov [decrypted + rcx], al

    ; Decrement counter
    dec rcx
    jnz .random_loop

    pop rbp
    ret
