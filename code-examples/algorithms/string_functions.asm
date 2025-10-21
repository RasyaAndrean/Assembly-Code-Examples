; string_functions.asm - String manipulation functions
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    str1 db "Hello, ", 0           ; First string
    str2 db "Assembly World!", 0   ; Second string
    result times 100 db 0          ; Buffer for result string
    newline db 0xA, 0              ; Newline character

section .text
    global _start

; Function to calculate string length
; Parameters: RDI = string address
; Returns: RAX = string length
strlen:
    push rdi              ; Save string address
    xor rax, rax          ; Clear counter

.len_loop:
    cmp byte [rdi], 0     ; Check for null terminator
    je .len_done          ; If zero, we're done
    inc rax               ; Increment counter
    inc rdi               ; Move to next character
    jmp .len_loop         ; Continue loop

.len_done:
    pop rdi               ; Restore string address
    ret                   ; Return length in RAX

; Function to copy string
; Parameters: RDI = destination, RSI = source
strcopy:
    push rdi              ; Save destination
    push rsi              ; Save source

.copy_loop:
    mov al, [rsi]         ; Load byte from source
    mov [rdi], al         ; Store byte to destination
    test al, al           ; Check if null terminator
    jz .copy_done         ; If zero, we're done
    inc rsi               ; Move to next source byte
    inc rdi               ; Move to next destination byte
    jmp .copy_loop        ; Continue loop

.copy_done:
    pop rsi               ; Restore registers
    pop rdi
    ret

; Function to concatenate strings
; Parameters: RDI = destination, RSI = source
strcat:
    push rdi              ; Save destination
    push rsi              ; Save source

    ; Find end of destination string
.find_end:
    cmp byte [rdi], 0     ; Check for null terminator
    je .copy_string       ; If found, start copying
    inc rdi               ; Move to next character
    jmp .find_end         ; Continue searching

.copy_string:
    ; Copy source string to end of destination
.cat_loop:
    mov al, [rsi]         ; Load byte from source
    mov [rdi], al         ; Store byte to destination
    test al, al           ; Check if null terminator
    jz .cat_done          ; If zero, we're done
    inc rsi               ; Move to next source byte
    inc rdi               ; Move to next destination byte
    jmp .cat_loop         ; Continue loop

.cat_done:
    pop rsi               ; Restore registers
    pop rdi
    ret

_start:
    ; Get length of first string
    mov rdi, str1
    call strlen
    ; RAX now contains length of str1

    ; Copy first string to result
    mov rdi, result
    mov rsi, str1
    call strcopy

    ; Concatenate second string to result
    mov rdi, result
    mov rsi, str2
    call strcat

    ; Print result
    ; First, calculate length of result string
    mov rdi, result
    call strlen

    ; Write syscall
    mov rdx, rax          ; Length of string
    mov rsi, result       ; Buffer address
    mov rdi, 1            ; stdout
    mov rax, 1            ; sys_write
    syscall

    ; Print newline
    mov rdx, 1            ; Length
    mov rsi, newline      ; Buffer
    mov rdi, 1            ; stdout
    mov rax, 1            ; sys_write
    syscall

    ; Exit
    mov rax, 60           ; sys_exit
    mov rdi, 0            ; Exit status
    syscall
