# Assembly Language Security Guide

This guide covers security considerations and best practices when programming in assembly language.

## 1. Buffer Overflow Prevention

### 1.1. Stack Buffer Overflows

Buffer overflows are one of the most common security vulnerabilities in assembly code. Here's how to prevent them:

**Vulnerable Code:**

```nasm
section .data
    buffer times 10 db 0    ; 10-byte buffer

section .text
    ; Vulnerable function that doesn't check bounds
read_input:
    push rbp
    mov rbp, rsp
    sub rsp, 10             ; Allocate 10 bytes on stack

    ; Reading input without bounds checking - DANGEROUS!
    mov rsi, buffer         ; Source buffer
    mov rdi, rsp            ; Destination (stack)
    mov rcx, 100            ; Copy 100 bytes (buffer overflow!)
    rep movsb

    leave
    ret
```

**Secure Code:**

```nasm
section .data
    buffer times 10 db 0    ; 10-byte buffer

section .text
    ; Secure function with bounds checking
read_input_secure:
    push rbp
    mov rbp, rsp
    sub rsp, 10             ; Allocate 10 bytes on stack

    ; Reading input with bounds checking
    mov rsi, buffer         ; Source buffer
    mov rdi, rsp            ; Destination (stack)
    mov rcx, 10             ; Copy only 10 bytes (buffer size)
    rep movsb

    leave
    ret
```

### 1.2. Input Validation

Always validate input lengths and contents:

```nasm
; Function to safely copy string with length checking
; Parameters: RDI = destination, RSI = source, RDX = max length
safe_string_copy:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx

    mov rbx, rdi            ; Save destination
    mov rcx, rdx            ; Max length
    xor rax, rax            ; Character counter

.copy_loop:
    ; Check if we've reached max length
    cmp rax, rcx
    jge .copy_done

    ; Check for null terminator
    mov dl, [rsi + rax]
    cmp dl, 0
    je .null_terminate

    ; Copy character
    mov [rbx + rax], dl
    inc rax
    jmp .copy_loop

.null_terminate:
    mov byte [rbx + rax], 0 ; Null terminate

.copy_done:
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret
```

## 2. Memory Safety

### 2.1. Proper Memory Management

Ensure proper allocation and deallocation of memory:

```nasm
; Function to allocate memory safely
; Parameters: RDI = size
; Returns: RAX = pointer to allocated memory or 0 on error
safe_malloc:
    ; In a real implementation, this would call the system's
    ; memory allocation function or manage a heap
    ; For this example, we'll simulate with a simple approach

    ; Check for reasonable size
    cmp rdi, 0
    je .error
    cmp rdi, 1000000        ; Arbitrary large limit
    jg .error

    ; In a real system, call brk or mmap
    ; For now, we'll just return a fixed address
    mov rax, 0x1000000      ; Simulated allocated memory
    ret

.error:
    xor rax, rax            ; Return NULL on error
    ret

; Function to free memory safely
; Parameters: RDI = pointer to memory
safe_free:
    ; In a real implementation, this would return memory to the system
    ; or mark it as available in a heap manager

    ; Validate pointer (basic check)
    cmp rdi, 0x1000000      ; Check if it's in our "allocated" range
    jl .invalid_pointer
    cmp rdi, 0x2000000      ; Upper bound check
    jg .invalid_pointer

    ; In a real implementation, mark memory as free
    ret

.invalid_pointer:
    ; Handle invalid pointer (log error, etc.)
    ret
```

### 2.2. Use-After-Free Prevention

Prevent accessing memory after it has been freed:

```nasm
section .bss
    memory_pool resb 1024   ; Simple memory pool
    pool_used resq 1        ; Flag to track if pool is in use

section .text
    ; Allocate memory from pool
allocate_from_pool:
    mov rax, [pool_used]
    cmp rax, 0
    jne .pool_busy          ; Pool already in use

    mov qword [pool_used], 1 ; Mark pool as used
    mov rax, memory_pool     ; Return pool address
    ret

.pool_busy:
    xor rax, rax            ; Return NULL
    ret

    ; Free memory in pool
free_pool:
    mov qword [pool_used], 0 ; Mark pool as free
    ret

    ; Safe access to pool memory
safe_pool_access:
    ; Parameters: RDI = offset into pool
    ; Check bounds
    cmp rdi, 1024
    jge .out_of_bounds

    ; Check if pool is allocated
    mov rax, [pool_used]
    cmp rax, 1
    jne .not_allocated

    ; Safe to access
    mov rax, memory_pool
    add rax, rdi
    ret

.out_of_bounds:
.not_allocated:
    xor rax, rax            ; Return NULL
    ret
```

## 3. Control Flow Integrity

### 3.1. Stack Protection

Implement stack canaries to detect stack smashing:

```nasm
section .data
    stack_cookie dq 0xCAFEBABEDEADBEEF  ; Random value

section .text
    ; Function with stack protection
protected_function:
    push rbp
    mov rbp, rsp

    ; Save stack cookie
    mov rax, [stack_cookie]
    mov [rbp - 8], rax      ; Store cookie below local variables

    sub rsp, 32             ; Allocate local variables

    ; Function body here
    ; ...

    ; Verify stack cookie before returning
.check_cookie:
    mov rax, [rbp - 8]
    mov rbx, [stack_cookie]
    cmp rax, rbx
    jne .stack_smashed      ; Cookie modified - stack smashed!

.normal_return:
    add rsp, 32
    pop rbp
    ret

.stack_smashed:
    ; Handle stack smashing (terminate, log, etc.)
    mov rax, 60             ; sys_exit
    mov rdi, 1              ; Exit with error code
    syscall
```

### 3.2. Return Address Protection

Protect return addresses from modification:

```nasm
section .data
    return_address_cookie dq 0xDEADBEEFCAFEBABE

section .text
    ; Function with return address protection
protected_return:
    push rbp
    mov rbp, rsp

    ; Save original return address
    mov rax, [rbp + 8]      ; Original return address
    mov rbx, [return_address_cookie]
    xor rax, rbx            ; XOR with cookie
    mov [rbp - 8], rax      ; Store encrypted return address

    ; Function body
    ; ...

    ; Verify return address before returning
.verify_return:
    mov rax, [rbp - 8]      ; Get encrypted return address
    mov rbx, [return_address_cookie]
    xor rax, rbx            ; Decrypt
    mov rbx, [rbp + 8]      ; Current return address
    cmp rax, rbx
    jne .return_address_corrupted

    pop rbp
    ret

.return_address_corrupted:
    ; Handle corrupted return address
    mov rax, 60             ; sys_exit
    mov rdi, 1              ; Exit with error
    syscall
```

## 4. Input Sanitization

### 4.1. Character Validation

Validate input characters to prevent injection attacks:

```nasm
; Function to validate string contains only alphanumeric characters
; Parameters: RDI = string address
; Returns: RAX = 1 if valid, 0 if invalid
validate_alphanumeric:
    push rbx
    push rcx
    push rdx

    mov rbx, rdi            ; String address
    xor rcx, rcx            ; Character index

.validate_loop:
    mov al, [rbx + rcx]     ; Load character
    cmp al, 0               ; Check for null terminator
    je .valid               ; End of string, valid

    ; Check if character is alphanumeric
    cmp al, '0'
    jl .invalid             ; Less than '0'
    cmp al, '9'
    jle .next_char          ; '0'-'9' are valid

    cmp al, 'A'
    jl .invalid             ; Between '9' and 'A'
    cmp al, 'Z'
    jle .next_char          ; 'A'-'Z' are valid

    cmp al, 'a'
    jl .invalid             ; Between 'Z' and 'a'
    cmp al, 'z'
    jg .invalid             ; Greater than 'z'
    ; 'a'-'z' are valid

.next_char:
    inc rcx                 ; Next character
    jmp .validate_loop

.valid:
    mov rax, 1
    jmp .done

.invalid:
    xor rax, rax            ; Return 0 for invalid

.done:
    pop rdx
    pop rcx
    pop rbx
    ret
```

### 4.2. Numeric Input Validation

Validate numeric input to prevent overflow:

```nasm
; Function to safely convert string to integer
; Parameters: RDI = string address
; Returns: RAX = integer value, RDX = 1 if valid, 0 if invalid
safe_atoi:
    push rbx
    push rcx
    push r8
    push r9
    push r10

    mov rbx, rdi            ; String address
    xor rcx, rcx            ; Character index
    xor r8, r8              ; Result
    mov r9, 10              ; Base
    mov r10, 0              ; Sign (0 = positive, 1 = negative)

    ; Check for sign
    mov al, [rbx]
    cmp al, '-'
    jne .no_negative
    mov r10, 1              ; Negative
    inc rcx                 ; Skip sign character
    jmp .convert_loop

.no_negative:
    cmp al, '+'
    jne .convert_loop
    inc rcx                 ; Skip sign character

.convert_loop:
    mov al, [rbx + rcx]     ; Load character
    cmp al, 0               ; Check for null terminator
    je .conversion_done     ; End of string

    ; Check if character is digit
    cmp al, '0'
    jl .invalid_input       ; Not a digit
    cmp al, '9'
    jg .invalid_input       ; Not a digit

    ; Convert character to digit
    sub al, '0'

    ; Check for overflow before multiplication
    mov rax, r8
    mul r9                  ; rax = r8 * 10
    jo .overflow            ; Jump if overflow

    ; Check for overflow before addition
    mov rbx, rax
    movzx rdx, al
    add rbx, rdx
    jo .overflow            ; Jump if overflow

    mov r8, rbx             ; Update result
    inc rcx                 ; Next character
    jmp .convert_loop

.conversion_done:
    mov rax, r8             ; Result
    cmp r10, 1              ; Check sign
    jne .positive
    neg rax                 ; Make negative

.positive:
    mov rdx, 1              ; Valid
    jmp .done

.invalid_input:
.overflow:
    xor rax, rax            ; Return 0
    mov rdx, 0              ; Invalid

.done:
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rbx
    ret
```

## 5. Secure Coding Practices

### 5.1. Zero-Sensitive Data

Clear sensitive data from memory when no longer needed:

```nasm
; Function to securely clear memory
; Parameters: RDI = address, RSI = length
secure_memzero:
    push rbx
    push rcx
    push rdx

    mov rbx, rdi            ; Address
    mov rcx, rsi            ; Length
    xor rax, rax            ; Zero value

.clear_loop:
    cmp rcx, 0
    je .clear_done
    mov [rbx], al           ; Clear byte
    inc rbx
    dec rcx
    jmp .clear_loop

.clear_done:
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to securely free memory
; Parameters: RDI = address, RSI = length
secure_free:
    ; Clear memory before freeing
    call secure_memzero

    ; In a real implementation, return memory to system
    ; free(rdi)
    ret
```

### 5.2. Constant-Time Comparisons

Prevent timing attacks with constant-time comparisons:

```nasm
; Constant-time string comparison to prevent timing attacks
; Parameters: RDI = string1, RSI = string2, RDX = length
; Returns: RAX = 0 if equal, 1 if different
constant_time_compare:
    push rbx
    push rcx
    push r8
    push r9
    push r10
    push r11

    mov rbx, rdi            ; String 1
    mov rcx, rsi            ; String 2
    mov r8, rdx             ; Length
    xor r9, r9              ; Difference accumulator
    xor r10, r10            ; Index

.compare_loop:
    cmp r10, r8
    jge .comparison_done

    mov al, [rbx + r10]     ; Load byte from string 1
    mov dl, [rcx + r10]     ; Load byte from string 2
    xor al, dl              ; XOR bytes
    or r9, rax              ; Accumulate differences

    inc r10
    jmp .compare_loop

.comparison_done:
    ; Convert any non-zero value to 1
    cmp r9, 0
    je .strings_equal
    mov rax, 1              ; Strings are different
    jmp .done

.strings_equal:
    xor rax, rax            ; Strings are equal

.done:
    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rbx
    ret
```

## 6. Error Handling

### 6.1. Graceful Error Recovery

Handle errors gracefully without exposing sensitive information:

```nasm
section .data
    error_msg db "An error occurred", 10, 0
    error_len equ $ - error_msg - 1

section .text
    ; Function with secure error handling
secure_operation:
    push rbp
    mov rbp, rsp

    ; Perform operation that might fail
    call risky_operation
    cmp rax, 0              ; Check for error
    jne .handle_error

    ; Success path
    mov rax, 1              ; Success
    jmp .cleanup

.handle_error:
    ; Log error securely (don't expose details)
    call log_error          ; Internal logging

    ; Return generic error code
    mov rax, 0              ; Generic error

.cleanup:
    pop rbp
    ret

risky_operation:
    ; Simulate operation that might fail
    ; Return 0 for success, non-zero for error
    xor rax, rax            ; Success
    ret

log_error:
    ; Securely log error without exposing details
    ; Implementation depends on system
    ret
```

## 7. System Interface Security

### 7.1. Secure System Calls

Validate parameters to system calls:

```nasm
; Secure wrapper for sys_open
; Parameters: RDI = filename, RSI = flags, RDX = mode
secure_open:
    push rbx
    push rcx

    ; Validate filename pointer
    cmp rdi, 0
    je .invalid_params

    ; Validate filename length (prevent very long paths)
    mov rbx, rdi
    xor rcx, rcx

.filename_check:
    cmp byte [rbx + rcx], 0
    je .filename_valid
    cmp rcx, 4096           ; Reasonable limit
    jg .invalid_params
    inc rcx
    jmp .filename_check

.filename_valid:
    ; Validate flags
    ; Check for dangerous flag combinations
    mov rbx, rsi
    and rbx, 0q1100o        ; Check for O_CREAT | O_TRUNC
    cmp rbx, 0q1100o
    je .dangerous_flags

    ; Make system call
    mov rax, 2              ; sys_open
    syscall
    jmp .done

.invalid_params:
.dangerous_flags:
    mov rax, -1             ; Error
    mov rdx, -13            ; EACCES - Permission denied

.done:
    pop rcx
    pop rbx
    ret
```

## Conclusion

Security in assembly language programming requires careful attention to detail and a deep understanding of how the system works. Key principles include:

1. **Validate all inputs** - Never trust external data
2. **Prevent buffer overflows** - Always check bounds
3. **Manage memory safely** - Track allocations and prevent use-after-free
4. **Protect control flow** - Use stack canaries and validate return addresses
5. **Sanitize sensitive data** - Clear memory when no longer needed
6. **Handle errors gracefully** - Don't expose internal details
7. **Use constant-time operations** - Prevent timing attacks

By following these practices, you can write assembly code that is not only fast and efficient but also secure against common vulnerabilities.
