; pthread_example.asm - POSIX threads example in assembly
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Note: This example requires linking with pthread library

section .data
    ; Messages
    start_msg db "Starting pthread example...", 10, 0
    start_msg_len equ $ - start_msg - 1

    thread_msg db "Thread %d: Calculating factorial of %d", 10, 0
    thread_msg_len equ $ - thread_msg - 1

    result_msg db "Thread %d result: %d", 10, 0
    result_msg_len equ $ - result_msg - 1

    main_wait_msg db "Main thread: Waiting for threads to complete...", 10, 0
    main_wait_msg_len equ $ - main_wait_msg - 1

    complete_msg db "All threads completed successfully!", 10, 0
    complete_msg_len equ $ - complete_msg - 1

    error_msg db "Error creating thread!", 10, 0
    error_msg_len equ $ - error_msg - 1

    newline db 10, 0

    ; Thread data
    thread_ids dq 0, 0, 0, 0    ; Space for 4 thread IDs
    thread_args dq 5, 7, 9, 11  ; Arguments for threads (numbers to calculate factorial)
    thread_results dq 0, 0, 0, 0 ; Results from threads

    ; Format strings for printf
    thread_format db "Thread %ld: Calculating factorial of %ld", 10, 0
    result_format db "Thread %ld result: %ld", 10, 0

section .bss
    ; Stack space for threads (not used in this simplified example)
    thread_stacks resb 32768    ; 32KB total for 4 threads (8KB each)

section .text
    global main
    extern printf
    extern pthread_create
    extern pthread_join

; Function to calculate factorial
; Parameter: RDI = number
; Returns: RAX = factorial
factorial:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx

    mov rbx, rdi            ; Number
    mov rax, 1              ; Result (initialize to 1)
    mov rcx, 1              ; Counter

.factorial_loop:
    cmp rcx, rbx
    jg .factorial_done
    mul rcx                 ; RAX = RAX * RCX
    inc rcx
    jmp .factorial_loop

.factorial_done:
    pop rcx
    pop rbx
    pop rbp
    ret

; Thread function
; Parameter: RDI = thread argument structure
thread_function:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; Extract thread ID and number from argument
    mov rbx, [rdi]          ; Thread ID
    mov rcx, [rdi + 8]      ; Number to calculate factorial

    ; Print thread start message
    mov rdi, thread_format
    mov rsi, rbx
    mov rdx, rcx
    call printf

    ; Calculate factorial
    mov rdi, rcx
    call factorial

    ; Store result
    mov [rdi + 16], rax     ; Store result in argument structure

    ; Print result
    mov rdi, result_format
    mov rsi, rbx
    mov rdx, rax
    call printf

    mov rax, rdi            ; Return argument structure
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret

; Main function
main:
    push rbp
    mov rbp, rsp
    sub rsp, 48             ; Allocate space for local variables

    ; Print start message
    mov rdi, start_msg
    mov rsi, start_msg_len
    call print_string

    ; Create 4 threads
    mov rbx, 0              ; Thread index

.create_threads:
    cmp rbx, 4
    jge .threads_created

    ; Prepare thread argument structure
    mov [rbp - 8], rbx                  ; Thread ID
    mov rax, [thread_args + rbx * 8]    ; Get argument
    mov [rbp - 16], rax                 ; Store argument
    mov qword [rbp - 24], 0             ; Initialize result

    ; Create thread
    ; pthread_create(thread_id, NULL, thread_function, &argument_structure)
    lea rdi, [thread_ids + rbx * 8]     ; Thread ID pointer
    xor rsi, rsi                        ; NULL attributes
    mov rdx, thread_function            ; Thread function
    lea rcx, [rbp - 24]                 ; Argument (pointer to structure)
    call pthread_create

    ; Check for error
    cmp rax, 0
    jne .thread_error

    inc rbx
    jmp .create_threads

.thread_error:
    mov rsi, error_msg
    mov rdx, error_msg_len
    call print_string
    mov rax, 1              ; Return error code
    jmp .main_done

.threads_created:
    ; Print main wait message
    mov rsi, main_wait_msg
    mov rdx, main_wait_msg_len
    call print_string

    ; Join threads
    mov rbx, 0              ; Thread index

.join_threads:
    cmp rbx, 4
    jge .threads_joined

    ; Join thread
    ; pthread_join(thread_id, NULL)
    mov rdi, [thread_ids + rbx * 8]     ; Thread ID
    xor rsi, rsi                        ; NULL return value
    call pthread_join

    inc rbx
    jmp .join_threads

.threads_joined:
    ; Print completion message
    mov rsi, complete_msg
    mov rdx, complete_msg_len
    call print_string

    ; Print results
    mov rbx, 0              ; Thread index

.print_results:
    cmp rbx, 4
    jge .results_printed

    mov rax, [thread_results + rbx * 8]
    ; Results would be printed here in a full implementation

    inc rbx
    jmp .print_results

.results_printed:
    mov rax, 0              ; Return success

.main_done:
    add rsp, 48
    pop rbp
    ret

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
