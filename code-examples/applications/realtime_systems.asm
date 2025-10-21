; realtime_systems.asm - Real-time systems programming concepts
; This program demonstrates real-time constraints and timing-sensitive operations

section .data
    msg_start db "=== Real-Time Systems Programming Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_deadline db "Deadline monitoring started...", 10, 0
    msg_deadline_len equ $ - msg_deadline

    msg_task1 db "Executing periodic task 1", 10, 0
    msg_task1_len equ $ - msg_task1

    msg_task2 db "Executing periodic task 2", 10, 0
    msg_task2_len equ $ - msg_task2

    msg_missed db "WARNING: Deadline missed!", 10, 0
    msg_missed_len equ $ - msg_missed

    msg_success db "All deadlines met successfully", 10, 0
    msg_success_len equ $ - msg_success

    ; Timing constants (in microseconds)
    period_task1 equ 100000  ; 100ms
    period_task2 equ 250000  ; 250ms
    deadline_task1 equ 90000 ; 90ms
    deadline_task2 equ 200000 ; 200ms

    ; Timer file descriptors
    timer_fd dq 0

section .bss
    start_time resq 1
    current_time resq 1
    task1_next resq 1
    task2_next resq 1
    missed_deadlines resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    mov rsi, msg_start          ; message
    mov rdx, msg_len            ; length
    syscall

    ; Initialize timing
    call init_timing

    ; Print deadline monitoring message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_deadline
    mov rdx, msg_deadline_len
    syscall

    ; Main real-time loop (simulate 5 iterations)
    mov rcx, 5                  ; Loop counter

.main_loop:
    ; Check if it's time for task 1
    call get_current_time
    mov rax, [current_time]
    cmp rax, [task1_next]
    jl .check_task2

    ; Execute task 1
    call execute_task1
    add qword [task1_next], period_task1

.check_task2:
    ; Check if it's time for task 2
    mov rax, [current_time]
    cmp rax, [task2_next]
    jl .delay

    ; Execute task 2
    call execute_task2
    add qword [task2_next], period_task2

.delay:
    ; Small delay to simulate system activity
    mov rax, 35                 ; nanosleep syscall
    mov rdi, 1000000            ; 1ms delay
    mov rsi, 0
    syscall

    dec rcx
    jnz .main_loop

    ; Check final results
    mov eax, [missed_deadlines]
    test eax, eax
    jnz .report_missed

    ; Report success
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_success
    mov rdx, msg_success_len
    syscall
    jmp .exit

.report_missed:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_missed
    mov rdx, msg_missed_len
    syscall

.exit:
    ; Exit program
    mov rax, 60                 ; sys_exit
    mov rdi, 0                  ; exit status
    syscall

; Initialize timing system
init_timing:
    push rbp
    mov rbp, rsp

    ; Get current time as baseline
    call get_current_time
    mov rax, [current_time]

    ; Set next execution times
    add rax, period_task1
    mov [task1_next], rax

    mov rax, [current_time]
    add rax, period_task2
    mov [task2_next], rax

    ; Reset counters
    mov dword [missed_deadlines], 0

    pop rbp
    ret

; Get current time (simulated)
get_current_time:
    push rbp
    mov rbp, rsp

    ; In a real system, we would use clock_gettime
    ; For this demo, we'll simulate increasing time
    mov rax, [start_time]
    add rax, 1000               ; Increment by 1000 units each call
    mov [current_time], rax
    mov [start_time], rax

    pop rbp
    ret

; Execute periodic task 1
execute_task1:
    push rbp
    mov rbp, rsp

    ; Record start time
    call get_current_time
    mov r8, [current_time]      ; Start time

    ; Print task message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_task1
    mov rdx, msg_task1_len
    syscall

    ; Simulate task work
    mov rcx, 1000000            ; Workload
.work_loop1:
    nop                         ; Simulate computation
    dec rcx
    jnz .work_loop1

    ; Check deadline
    call get_current_time
    mov r9, [current_time]      ; End time
    sub r9, r8                  ; Execution time

    ; Compare with deadline
    mov rax, deadline_task1
    cmp r9, rax
    jle .task1_success

    ; Deadline missed
    inc dword [missed_deadlines]
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_missed
    mov rdx, msg_missed_len
    syscall

.task1_success:
    pop rbp
    ret

; Execute periodic task 2
execute_task2:
    push rbp
    mov rbp, rsp

    ; Record start time
    call get_current_time
    mov r8, [current_time]      ; Start time

    ; Print task message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_task2
    mov rdx, msg_task2_len
    syscall

    ; Simulate task work
    mov rcx, 2000000            ; Larger workload
.work_loop2:
    nop                         ; Simulate computation
    dec rcx
    jnz .work_loop2

    ; Check deadline
    call get_current_time
    mov r9, [current_time]      ; End time
    sub r9, r8                  ; Execution time

    ; Compare with deadline
    mov rax, deadline_task2
    cmp r9, rax
    jle .task2_success

    ; Deadline missed
    inc dword [missed_deadlines]
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_missed
    mov rdx, msg_missed_len
    syscall

.task2_success:
    pop rbp
    ret
