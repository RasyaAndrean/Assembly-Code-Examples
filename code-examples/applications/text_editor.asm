; text_editor.asm - Simple text editor implementation
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes (Linux only)

section .data
    ; Editor messages
    welcome_msg db "Simple Text Editor v1.0", 10
                  db "Commands: :w filename (write), :q (quit), :h (help)", 10
                  db "Enter text (end with empty line):", 10, 0
    welcome_len equ $ - welcome_msg - 1

    prompt_msg db "> ", 0
    prompt_len equ $ - prompt_msg - 1

    help_msg db "Editor Commands:", 10
              db "  :w filename  - Write buffer to file", 10
              db "  :q           - Quit editor", 10
              db "  :h           - Show this help", 10
              db "  Any other line is added to the text buffer", 10, 0
    help_len equ $ - help_msg - 1

    unknown_cmd_msg db "Unknown command. Type :h for help.", 10, 0
    unknown_cmd_len equ $ - unknown_cmd_msg - 1

    quit_msg db "Goodbye!", 10, 0
    quit_len equ $ - quit_msg - 1

    error_msg db "Error occurred", 10, 0
    error_len equ $ - error_msg - 1

    newline db 10, 0

    ; File operation messages
    writing_msg db "Writing to file: ", 0
    writing_len equ $ - writing_msg - 1

    written_msg db " bytes written.", 10, 0
    written_len equ $ - written_msg - 1

    ; Buffer for user input
    input_buffer times 256 db 0
    text_buffer times 8192 db 0
    filename_buffer times 256 db 0

    ; Command strings
    cmd_write db ":w", 0
    cmd_quit db ":q", 0
    cmd_help db ":h", 0

section .bss
    text_length resq 1      ; Length of text in buffer
    input_length resq 1     ; Length of current input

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

; Function to read a line from stdin
; Parameters: RDI = buffer address, RSI = max length
; Returns: RAX = number of bytes read
read_line:
    push rbx
    push rcx
    push rdx
    push rdi
    push rsi
    push r8
    push r9
    push r10
    push r11

    mov rbx, rdi            ; Buffer address
    mov rcx, rsi            ; Max length
    xor r8, r8              ; Bytes read counter
    mov r9, 0               ; Newline found flag

.read_loop:
    ; Check if buffer is full
    cmp r8, rcx
    jge .read_done

    ; Read one byte
    mov rax, 0              ; sys_read
    mov rdi, 0              ; stdin
    mov rsi, rbx            ; Buffer address
    mov rdx, 1              ; Read one byte
    syscall

    ; Check for error or EOF
    cmp rax, 0
    jle .read_done

    ; Check for newline
    mov al, [rbx]
    cmp al, 10              ; Newline character
    je .newline_found

    ; Check for carriage return (ignore)
    cmp al, 13              ; Carriage return
    je .skip_char

    ; Store character
    inc rbx
    inc r8
    jmp .read_loop

.newline_found:
    mov r9, 1               ; Set newline flag
    inc r8                  ; Count newline
    jmp .read_done

.skip_char:
    ; Don't store carriage return
    jmp .read_loop

.read_done:
    ; Null terminate the string if newline was found
    cmp r9, 1
    jne .no_termination
    dec rbx                 ; Point to newline position
    mov byte [rbx], 0       ; Replace newline with null

.no_termination:
    mov rax, r8             ; Return bytes read

    pop r11
    pop r10
    pop r9
    pop r8
    pop rsi
    pop rdi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to append string to text buffer
; Parameters: RDI = source string
append_to_buffer:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    push r8
    push r9

    ; Calculate source string length
    mov rbx, rdi            ; Source string
    xor rcx, rcx            ; Character counter

.source_len_loop:
    cmp byte [rbx + rcx], 0
    je .source_len_done
    inc rcx
    jmp .source_len_loop

.source_len_done:
    ; Check if there's enough space in text buffer
    mov rax, [text_length]
    add rax, rcx            ; New length
    add rax, 2              ; Add space for newline and null
    cmp rax, 8192           ; Buffer size
    jg .buffer_full

    ; Copy string to text buffer
    mov rbx, text_buffer    ; Destination
    mov r8, [text_length]   ; Current text length
    add rbx, r8             ; Point to end of current text

    mov rsi, rdi            ; Source string
    xor r9, r9              ; Copy counter

.copy_loop:
    mov al, [rsi + r9]
    cmp al, 0
    je .copy_done
    mov [rbx + r9], al
    inc r9
    jmp .copy_loop

.copy_done:
    ; Add newline
    mov byte [rbx + r9], 10
    inc r9

    ; Update text length
    add r8, r9
    mov [text_length], r8

    jmp .done

.buffer_full:
    ; Handle buffer full condition
    ; For simplicity, we'll just ignore it

.done:
    pop r9
    pop r8
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to compare two strings
; Parameters: RDI = string1, RSI = string2
; Returns: RAX = 0 if equal, 1 if different
strcmp:
    push rbx
    push rcx
    push rdx

    mov rbx, rdi            ; String 1
    mov rcx, rsi            ; String 2
    xor rax, rax            ; Result (0 = equal)

.compare_loop:
    mov dl, [rbx]           ; Load character from string 1
    mov dh, [rcx]           ; Load character from string 2

    cmp dl, dh              ; Compare characters
    jne .not_equal          ; Characters differ

    cmp dl, 0               ; Check for end of string
    je .equal               ; Both strings ended

    inc rbx                 ; Next character in string 1
    inc rcx                 ; Next character in string 2
    jmp .compare_loop

.not_equal:
    mov rax, 1              ; Strings are different

.equal:
    ; RAX already 0 for equal

    pop rdx
    pop rcx
    pop rbx
    ret

; Function to parse filename from write command
; Parameters: RDI = command string
; Returns: RAX = filename address or 0 if invalid
parse_filename:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    push r8
    push r9

    mov rbx, rdi            ; Command string
    xor rcx, rcx            ; Character index

    ; Skip ":w"
    add rbx, 2
    add rcx, 2

    ; Skip spaces
.skip_spaces:
    mov al, [rbx + rcx]
    cmp al, ' '
    jne .spaces_skipped
    inc rcx
    jmp .skip_spaces

.spaces_skipped:
    ; Check if there's a filename
    cmp byte [rbx + rcx], 0
    je .no_filename

    ; Copy filename to filename_buffer
    mov rsi, rbx            ; Source (command string)
    add rsi, rcx            ; Point to filename
    mov rdi, filename_buffer ; Destination
    xor r8, r8              ; Copy counter

.copy_filename:
    mov al, [rsi + r8]
    cmp al, 0
    je .copy_done
    cmp al, ' '             ; Stop at space
    je .copy_done
    mov [rdi + r8], al
    inc r8
    jmp .copy_filename

.copy_done:
    mov byte [rdi + r8], 0  ; Null terminate
    mov rax, rdi            ; Return filename address
    jmp .done

.no_filename:
    xor rax, rax            ; Return 0

.done:
    pop r9
    pop r8
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to write text buffer to file
; Parameters: RDI = filename
write_to_file:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    push r8
    push r9
    push r10
    push r11

    ; Print writing message
    mov rsi, writing_msg
    mov rdx, writing_len
    call print_string

    ; Print filename
    mov rbx, rdi            ; Filename
    xor rcx, rcx            ; Length counter

.filename_len:
    cmp byte [rbx + rcx], 0
    je .filename_len_done
    inc rcx
    jmp .filename_len

.filename_len_done:
    mov rsi, rbx
    mov rdx, rcx
    call print_string

    ; Print newline
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Open file for writing
    mov rax, 2              ; sys_open
    mov rdi, filename_buffer ; filename
    mov rsi, 0q101o         ; O_WRONLY | O_CREAT | O_TRUNC
    mov rdx, 0o644          ; File permissions
    syscall

    cmp rax, 0
    jl .write_error

    mov rbx, rax            ; Save file descriptor

    ; Write text buffer to file
    mov rax, 1              ; sys_write
    mov rdi, rbx            ; file descriptor
    mov rsi, text_buffer    ; text buffer
    mov rdx, [text_length]  ; text length
    syscall

    cmp rax, 0
    jl .write_error_close

    mov r8, rax             ; Save bytes written

    ; Close file
    mov rax, 3              ; sys_close
    mov rdi, rbx            ; file descriptor
    syscall

    ; Print bytes written
    mov rdi, r8             ; Bytes written
    call print_decimal

    mov rsi, written_msg
    mov rdx, written_len
    call print_string

    jmp .write_done

.write_error_close:
    push rax                ; Save error code
    mov rax, 3              ; sys_close
    mov rdi, rbx            ; file descriptor
    syscall
    pop rax                 ; Restore error code

.write_error:
    mov rsi, error_msg
    mov rdx, error_len
    call print_string

.write_done:
    pop r11
    pop r10
    pop r9
    pop r8
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to print a decimal number
; Parameter: RDI = number to print
print_decimal:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    mov rax, rdi            ; Number to print
    mov rbx, 10             ; Divisor
    mov rcx, 0              ; Digit counter

    ; Handle zero case
    cmp rax, 0
    jne .convert
    mov byte [rsp], '0'
    inc rcx
    jmp .print

.convert:
    ; Convert number to digits
    cmp rax, 0
    je .print
    xor rdx, rdx
    div rbx
    add dl, '0'             ; Convert to ASCII
    push rdx                ; Push digit onto stack
    inc rcx
    jmp .convert

.print:
    ; Print digits
    cmp rcx, 0
    je .done
    pop rax
    mov [rsp], al
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    syscall
    dec rcx
    jmp .print

.done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

; Main editor loop
editor_loop:
    ; Print prompt
    mov rsi, prompt_msg
    mov rdx, prompt_len
    call print_string

    ; Read user input
    mov rdi, input_buffer
    mov rsi, 255
    call read_line
    mov [input_length], rax

    ; Check for empty line (exit)
    cmp rax, 1              ; Only newline character
    je .exit_editor

    ; Check for commands
    mov rdi, input_buffer
    mov rsi, cmd_write
    call strcmp
    cmp rax, 0
    je .write_command

    mov rdi, input_buffer
    mov rsi, cmd_quit
    call strcmp
    cmp rax, 0
    je .quit_command

    mov rdi, input_buffer
    mov rsi, cmd_help
    call strcmp
    cmp rax, 0
    je .help_command

    ; Check if it's a write command with filename
    cmp byte [input_buffer], ':'
    jne .add_to_buffer
    cmp byte [input_buffer + 1], 'w'
    jne .unknown_command

    ; Parse filename and write
    mov rdi, input_buffer
    call parse_filename
    cmp rax, 0
    je .unknown_command

    mov rdi, rax            ; Filename
    call write_to_file
    jmp .continue_loop

.add_to_buffer:
    ; Add input to text buffer
    mov rdi, input_buffer
    call append_to_buffer
    jmp .continue_loop

.write_command:
    ; For simplicity, we'll treat ":w" without filename as invalid
    mov rsi, unknown_cmd_msg
    mov rdx, unknown_cmd_len
    call print_string
    jmp .continue_loop

.quit_command:
    ; Print goodbye message and exit
    mov rsi, quit_msg
    mov rdx, quit_len
    call print_string
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall

.help_command:
    ; Print help message
    mov rsi, help_msg
    mov rdx, help_len
    call print_string
    jmp .continue_loop

.unknown_command:
    ; Print unknown command message
    mov rsi, unknown_cmd_msg
    mov rdx, unknown_cmd_len
    call print_string
    jmp .continue_loop

.exit_editor:
    ; Exit editor
    mov rsi, quit_msg
    mov rdx, quit_len
    call print_string
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall

.continue_loop:
    jmp editor_loop

_start:
    ; Initialize text length
    mov qword [text_length], 0

    ; Print welcome message
    mov rsi, welcome_msg
    mov rdx, welcome_len
    call print_string

    ; Enter editor loop
    jmp editor_loop
