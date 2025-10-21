section .data
    filename db 'test.txt', 0
    file_contents db 'This is test content written by assembly code.', 10, 0
    content_len equ $ - file_contents - 1
    success_msg db 'File operations completed successfully!', 10, 0
    success_len equ $ - success_msg - 1
    error_msg db 'Error occurred during file operations!', 10, 0
    error_len equ $ - error_msg - 1

section .bss
    fd resq 1       ; File descriptor storage

section .text
    global _start

; System call numbers for x86-64 Linux
SYS_OPEN equ 2
SYS_WRITE equ 1
SYS_CLOSE equ 3
SYS_EXIT equ 60

; File flags
O_CREAT equ 0q100
O_WRONLY equ 0q1

; File permissions
S_IRWXU equ 0q700
S_IRGRP equ 0q40
S_IROTH equ 0q4

_start:
    ; Create/open file for writing
    mov rax, SYS_OPEN          ; sys_open
    mov rdi, filename          ; filename
    mov rsi, O_CREAT | O_WRONLY ; flags
    mov rdx, S_IRWXU | S_IRGRP | S_IROTH ; permissions
    syscall

    ; Check for error
    cmp rax, 0
    jl error_handler

    ; Store file descriptor
    mov [fd], rax

    ; Write to file
    mov rax, SYS_WRITE         ; sys_write
    mov rdi, [fd]              ; file descriptor
    mov rsi, file_contents     ; data to write
    mov rdx, content_len       ; number of bytes
    syscall

    ; Check for error
    cmp rax, 0
    jl error_handler

    ; Close file
    mov rax, SYS_CLOSE         ; sys_close
    mov rdi, [fd]              ; file descriptor
    syscall

    ; Check for error
    cmp rax, 0
    jl error_handler

    ; Print success message
    mov rax, SYS_WRITE         ; sys_write
    mov rdi, 1                 ; stdout
    mov rsi, success_msg       ; message
    mov rdx, success_len       ; length
    syscall

    ; Exit successfully
    mov rax, SYS_EXIT          ; sys_exit
    mov rdi, 0                 ; exit status
    syscall

error_handler:
    ; Print error message
    mov rax, SYS_WRITE         ; sys_write
    mov rdi, 2                 ; stderr
    mov rsi, error_msg         ; message
    mov rdx, error_len         ; length
    syscall

    ; Exit with error
    mov rax, SYS_EXIT          ; sys_exit
    mov rdi, 1                 ; exit status
    syscall
