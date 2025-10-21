; file_io.asm - File input/output operations example
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    filename db "test.txt", 0              ; Name of file to create
    write_msg db "Hello, File IO!", 10     ; Message to write (with newline)
    write_len equ $ - write_msg            ; Length of message
    read_buffer times 100 db 0             ; Buffer to read data into
    success_msg db "File operations completed successfully!", 10, 0
    success_len equ $ - success_msg - 1
    error_msg db "Error in file operation!", 10, 0
    error_len equ $ - error_msg - 1

section .text
    global _start

; Function to create and write to a file
; Returns: RAX = file descriptor (positive) or error (negative)
create_and_write_file:
    ; sys_open - create/write to file
    mov rax, 2              ; sys_open
    mov rdi, filename       ; filename
    mov rsi, 0q101o         ; O_WRONLY | O_CREAT | O_TRUNC (octal)
    mov rdx, 0o644          ; File permissions (rw-r--r--)
    syscall

    ; Check for error
    cmp rax, 0
    jl .error               ; If negative, it's an error

    ; Save file descriptor
    mov rbx, rax            ; Save file descriptor

    ; sys_write - write data to file
    mov rax, 1              ; sys_write
    mov rdi, rbx            ; file descriptor
    mov rsi, write_msg      ; message to write
    mov rdx, write_len      ; message length
    syscall

    ; Check for error
    cmp rax, 0
    jl .error_close         ; If negative, it's an error

    ; sys_close - close file
    mov rax, 3              ; sys_close
    mov rdi, rbx            ; file descriptor
    syscall

    ; Check for error
    cmp rax, 0
    jl .error               ; If negative, it's an error

    ; Return success
    mov rax, 1              ; Success
    ret

.error_close:
    ; Close file before returning error
    push rax                ; Save error code
    mov rax, 3              ; sys_close
    mov rdi, rbx            ; file descriptor
    syscall
    pop rax                 ; Restore error code

.error:
    ; Return error (negative value)
    neg rax                 ; Make it negative
    ret

; Function to read from a file
; Returns: RAX = bytes read (positive) or error (negative)
read_from_file:
    ; sys_open - open file for reading
    mov rax, 2              ; sys_open
    mov rdi, filename       ; filename
    mov rsi, 0q0o           ; O_RDONLY (octal)
    mov rdx, 0              ; Not used for reading
    syscall

    ; Check for error
    cmp rax, 0
    jl .error               ; If negative, it's an error

    ; Save file descriptor
    mov rbx, rax            ; Save file descriptor

    ; sys_read - read data from file
    mov rax, 0              ; sys_read
    mov rdi, rbx            ; file descriptor
    mov rsi, read_buffer    ; buffer to read into
    mov rdx, 100            ; maximum bytes to read
    syscall

    ; Check for error
    cmp rax, 0
    jl .error_close         ; If negative, it's an error

    ; Save bytes read
    mov rcx, rax            ; Save bytes read

    ; sys_close - close file
    mov rax, 3              ; sys_close
    mov rdi, rbx            ; file descriptor
    syscall

    ; Check for error
    cmp rax, 0
    jl .error               ; If negative, it's an error

    ; Return bytes read
    mov rax, rcx            ; Return bytes read
    ret

.error_close:
    ; Close file before returning error
    push rax                ; Save error code
    mov rax, 3              ; sys_close
    mov rdi, rbx            ; file descriptor
    syscall
    pop rax                 ; Restore error code

.error:
    ; Return error (negative value)
    neg rax                 ; Make it negative
    ret

_start:
    ; Create and write to file
    call create_and_write_file

    ; Check result
    cmp rax, 0
    jg .read_file           ; If positive, continue
    jmp .error              ; If negative, error

.read_file:
    ; Read from file
    call read_from_file

    ; Check result
    cmp rax, 0
    jg .success             ; If positive, continue
    jmp .error              ; If negative, error

.success:
    ; Print success message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, success_msg    ; success message
    mov rdx, success_len    ; message length
    syscall
    jmp .exit

.error:
    ; Print error message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, error_msg      ; error message
    mov rdx, error_len      ; message length
    syscall

.exit:
    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
