section .data
    page_size dd 4096          ; Standard page size on x86-64
    msg_info db 'Virtual Memory Management Example', 10, 0
    msg_info_len equ $ - msg_info - 1
    msg_mapping db 'Creating memory mapping...', 10, 0
    msg_mapping_len equ $ - msg_mapping - 1
    msg_success db 'Memory mapping created successfully!', 10, 0
    msg_success_len equ $ - msg_success - 1
    msg_error db 'Error creating memory mapping!', 10, 0
    msg_error_len equ $ - msg_error - 1

section .bss
    mapped_address resq 1      ; Store mapped address

section .text
    global _start

; System call numbers for x86-64 Linux
SYS_MMAP equ 9
SYS_MUNMAP equ 11
SYS_WRITE equ 1
SYS_EXIT equ 60

; mmap flags
MAP_PRIVATE equ 0x2
MAP_ANONYMOUS equ 0x20
PROT_READ equ 0x1
PROT_WRITE equ 0x2

_start:
    ; Print info message
    mov rax, SYS_WRITE
    mov rdi, 1                 ; stdout
    mov rsi, msg_info
    mov rdx, msg_info_len
    syscall

    ; Print mapping message
    mov rax, SYS_WRITE
    mov rdi, 1                 ; stdout
    mov rsi, msg_mapping
    mov rdx, msg_mapping_len
    syscall

    ; Create anonymous memory mapping
    mov rax, SYS_MMAP          ; sys_mmap
    mov rdi, 0                 ; Let kernel choose address
    mov rsi, [page_size]       ; Size (one page)
    mov rdx, PROT_READ | PROT_WRITE  ; Read/write permissions
    mov r10, MAP_PRIVATE | MAP_ANONYMOUS ; Mapping type
    mov r8, -1                 ; File descriptor (not used for anonymous)
    mov r9, 0                  ; Offset (not used for anonymous)
    syscall

    ; Check for error (mmap returns -1 on error)
    cmp rax, -1
    je error_handler

    ; Store mapped address
    mov [mapped_address], rax

    ; Write data to mapped memory
    mov rdi, rax               ; Mapped address
    mov byte [rdi], 42         ; Write a value to the first byte

    ; Print success message
    mov rax, SYS_WRITE
    mov rdi, 1                 ; stdout
    mov rsi, msg_success
    mov rdx, msg_success_len
    syscall

    ; Demonstrate memory access
    mov rdi, [mapped_address]
    mov al, [rdi]              ; Read the value we wrote

    ; Unmap memory
    mov rax, SYS_MUNMAP        ; sys_munmap
    mov rdi, [mapped_address]  ; Address to unmap
    mov rsi, [page_size]       ; Size to unmap
    syscall

    ; Exit successfully
    mov rax, SYS_EXIT
    mov rdi, 0                 ; Exit status
    syscall

error_handler:
    ; Print error message
    mov rax, SYS_WRITE
    mov rdi, 2                 ; stderr
    mov rsi, msg_error
    mov rdx, msg_error_len
    syscall

    ; Exit with error
    mov rax, SYS_EXIT
    mov rdi, 1                 ; Exit status
    syscall
