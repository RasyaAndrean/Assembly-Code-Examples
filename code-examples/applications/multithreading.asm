; multithreading.asm - Multithreading example in assembly
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes (Linux only)

section .data
    ; Messages
    start_msg db "Starting multithreading example...", 10, 0
    start_msg_len equ $ - start_msg - 1

    thread1_msg db "Thread 1: Working...", 10, 0
    thread1_msg_len equ $ - thread1_msg - 1

    thread2_msg db "Thread 2: Working...", 10, 0
    thread2_msg_len equ $ - thread2_msg - 1

    main_msg db "Main thread: Waiting for threads to complete...", 10, 0
    main_msg_len equ $ - main_msg - 1

    complete_msg db "All threads completed!", 10, 0
    complete_msg_len equ $ - complete_msg - 1

    newline db 10, 0

    ; Thread data
    thread1_id dq 0
    thread2_id dq 0
    thread1_result dq 0
    thread2_result dq 0

    ; Shared data
    shared_counter dq 0
    mutex dq 0

section .bss
    thread1_stack resb 8192    ; 8KB stack for thread 1
    thread2_stack resb 8192    ; 8KB stack for thread 2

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

; Function to create a thread
; Parameters: RDI = function address, RSI = stack pointer
; Returns: RAX = thread ID
create_thread:
    ; In a real implementation, this would use clone() system call
    ; For this example, we'll simulate thread creation

    ; For demonstration purposes, we'll just return a fake thread ID
    mov rax, rdi            ; Use function address as thread ID
    ret

; Function to join a thread
; Parameters: RDI = thread ID
join_thread:
    ; In a real implementation, this would wait for thread completion
    ; For this example, we'll just simulate waiting
    push rdi
    push rsi
    push rdx

    ; Simulate some work
    mov rcx, 1000000
.wait_loop:
    nop
    loop .wait_loop

    pop rdx
    pop rsi
    pop rdi
    ret

; Thread 1 function
thread1_function:
    push rbp
    mov rbp, rsp

    ; Print thread 1 message
    mov rsi, thread1_msg
    mov rdx, thread1_msg_len
    call print_string

    ; Do some work
    mov rcx, 5
.work_loop1:
    ; Simulate work
    push rcx
    mov rcx, 100000
.work_delay1:
    nop
    loop .work_delay1
    pop rcx

    ; Access shared data with simple mutex
    ; Note: This is a very basic mutex implementation for demonstration
    mov rax, 1
.lock_loop1:
    xor rbx, rbx
    lock cmpxchg [mutex], rax
    jne .lock_loop1

    ; Critical section - increment shared counter
    mov rax, [shared_counter]
    inc rax
    mov [shared_counter], rax

    ; Release mutex
    mov qword [mutex], 0

    ; Store result
    mov qword [thread1_result], 42

    pop rbp
    ret

; Thread 2 function
thread2_function:
    push rbp
    mov rbp, rsp

    ; Print thread 2 message
    mov rsi, thread2_msg
    mov rdx, thread2_msg_len
    call print_string

    ; Do some work
    mov rcx, 3
.work_loop2:
    ; Simulate work
    push rcx
    mov rcx, 150000
.work_delay2:
    nop
    loop .work_delay2
    pop rcx

    ; Access shared data with simple mutex
    mov rax, 1
.lock_loop2:
    xor rbx, rbx
    lock cmpxchg [mutex], rax
    jne .lock_loop2

    ; Critical section - increment shared counter
    mov rax, [shared_counter]
    inc rax
    mov [shared_counter], rax

    ; Release mutex
    mov qword [mutex], 0

    ; Store result
    mov qword [thread2_result], 84

    pop rbp
    ret

; Function to demonstrate atomic operations
; Parameters: RDI = value to add to shared counter
atomic_add_demo:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx

    mov rbx, rdi            ; Value to add

.atomic_loop:
    mov rax, [shared_counter]  ; Load current value
    mov rcx, rax               ; Copy to RCX
    add rcx, rbx               ; Add the value
    lock cmpxchg [shared_counter], rcx  ; Atomic compare and exchange
    jne .atomic_loop           ; Retry if not successful

    pop rcx
    pop rbx
    pop rbp
    ret

; Main function
_start:
    ; Print start message
    mov rsi, start_msg
    mov rdx, start_msg_len
    call print_string

    ; Demonstrate atomic operations
    mov rdi, 10
    call atomic_add_demo

    mov rdi, 5
    call atomic_add_demo

    ; Print shared counter value
    mov rsi, shared_counter
    mov rdx, 8
    call print_string

    ; Create threads
    ; Note: In a real implementation, we would use the clone() system call
    ; For this example, we'll simulate thread creation and execution

    mov rsi, thread1_msg
    mov rdx, thread1_msg_len
    call print_string

    mov rsi, thread2_msg
    mov rdx, thread2_msg_len
    call print_string

    ; Simulate thread work
    mov rdi, thread1_function
    call rdi

    mov rdi, thread2_function
    call rdi

    ; Print main thread message
    mov rsi, main_msg
    mov rdx, main_msg_len
    call print_string

    ; Simulate joining threads
    mov rdi, thread1_function  ; Fake thread ID
    call join_thread

    mov rdi, thread2_function  ; Fake thread ID
    call join_thread

    ; Print completion message
    mov rsi, complete_msg
    mov rdx, complete_msg_len
    call print_string

    ; Print results
    mov rsi, shared_counter
    mov rdx, 8
    call print_string

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
