; rtos_concepts.asm - Real-Time Operating System concepts in assembly
; This program demonstrates RTOS scheduling and task management concepts

section .data
    msg_start db "=== RTOS Concepts Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_init db "Initializing RTOS scheduler...", 10, 0
    msg_init_len equ $ - msg_init

    msg_task db "Creating RTOS tasks...", 10, 0
    msg_task_len equ $ - msg_task

    msg_schedule db "Running task scheduler...", 10, 0
    msg_schedule_len equ $ - msg_schedule

    msg_priority db "Testing priority scheduling...", 10, 0
    msg_priority_len equ $ - msg_priority

    msg_preempt db "Testing preemption...", 10, 0
    msg_preempt_len equ $ - msg_preempt

    msg_done db "RTOS concepts demonstration completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Task definitions
    task_count equ 4
    task_stack_size equ 1024

    ; Task control block structure
    tcb_size equ 64
    tcb_task_id_offset equ 0
    tcb_state_offset equ 4
    tcb_priority_offset equ 8
    tcb_stack_ptr_offset equ 12
    tcb_stack_base_offset equ 16
    tcb_entry_point_offset equ 20
    tcb_data_offset equ 24

    ; Task states
    TASK_READY equ 0
    TASK_RUNNING equ 1
    TASK_BLOCKED equ 2
    TASK_SUSPENDED equ 3

    ; Task priorities
    PRIORITY_HIGH equ 1
    PRIORITY_MEDIUM equ 2
    PRIORITY_LOW equ 3

section .bss
    ; Task control blocks
    task_control_blocks resb (tcb_size * task_count)

    ; Task stacks
    task_stacks resb (task_stack_size * task_count)

    ; Scheduler data
    current_task_id resd 1
    task_ready_queue resd task_count
    task_ready_count resd 1

    ; System timer
    system_tick resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    mov rsi, msg_start          ; message
    mov rdx, msg_len            ; length
    syscall

    ; Initialize RTOS scheduler
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_init
    mov rdx, msg_init_len
    syscall

    call initialize_rtos_scheduler

    ; Create RTOS tasks
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_task
    mov rdx, msg_task_len
    syscall

    call create_rtos_tasks

    ; Run task scheduler
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_schedule
    mov rdx, msg_schedule_len
    syscall

    call run_task_scheduler

    ; Test priority scheduling
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_priority
    mov rdx, msg_priority_len
    syscall

    call test_priority_scheduling

    ; Test preemption
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_preempt
    mov rdx, msg_preempt_len
    syscall

    call test_preemption

    ; Completion message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_done
    mov rdx, msg_done_len
    syscall

    ; Exit program
    mov rax, 60                 ; sys_exit
    mov rdi, 0                  ; exit status
    syscall

; Initialize RTOS scheduler
initialize_rtos_scheduler:
    push rbp
    mov rbp, rsp

    ; Initialize scheduler data
    mov dword [current_task_id], 0
    mov dword [task_ready_count], 0
    mov dword [system_tick], 0

    ; Clear task ready queue
    mov rdi, task_ready_queue
    mov rcx, task_count
    xor eax, eax
    rep stosd

    pop rbp
    ret

; Create RTOS tasks
create_rtos_tasks:
    push rbp
    mov rbp, rsp

    ; Create task 1 - High priority
    mov edi, 0                  ; Task ID
    mov esi, TASK_READY         ; Initial state
    mov edx, PRIORITY_HIGH      ; Priority
    mov ecx, task1_entry        ; Entry point
    call create_task

    ; Create task 2 - Medium priority
    mov edi, 1                  ; Task ID
    mov esi, TASK_READY         ; Initial state
    mov edx, PRIORITY_MEDIUM    ; Priority
    mov ecx, task2_entry        ; Entry point
    call create_task

    ; Create task 3 - Low priority
    mov edi, 2                  ; Task ID
    mov esi, TASK_READY         ; Initial state
    mov edx, PRIORITY_LOW       ; Priority
    mov ecx, task3_entry        ; Entry point
    call create_task

    ; Create task 4 - Medium priority
    mov edi, 3                  ; Task ID
    mov esi, TASK_READY         ; Initial state
    mov edx, PRIORITY_MEDIUM    ; Priority
    mov ecx, task4_entry        ; Entry point
    call create_task

    pop rbp
    ret

; Create a single task
create_task:
    push rbp
    mov rbp, rsp

    ; Calculate TCB address
    mov eax, tcb_size
    mul edi                     ; Task ID
    mov ebx, task_control_blocks
    add ebx, eax                ; TCB address

    ; Initialize TCB fields
    mov [ebx + tcb_task_id_offset], edi     ; Task ID
    mov [ebx + tcb_state_offset], esi       ; State
    mov [ebx + tcb_priority_offset], edx    ; Priority

    ; Set up stack pointer
    mov eax, task_stack_size
    mul edi                     ; Task ID
    mov ecx, task_stacks
    add ecx, eax
    add ecx, task_stack_size    ; Point to top of stack
    mov [ebx + tcb_stack_ptr_offset], ecx   ; Stack pointer
    mov [ebx + tcb_stack_base_offset], ecx  ; Stack base

    ; Set entry point
    mov [ebx + tcb_entry_point_offset], r9  ; Entry point

    ; Add to ready queue
    mov eax, [task_ready_count]
    mov [task_ready_queue + eax * 4], edi
    inc dword [task_ready_count]

    pop rbp
    ret

; Run task scheduler
run_task_scheduler:
    push rbp
    mov rbp, rsp

    ; Simulate running scheduler for 10 ticks
    mov ecx, 10

.scheduler_loop:
    ; Increment system tick
    inc dword [system_tick]

    ; Perform task scheduling
    call schedule_next_task

    ; Decrement loop counter
    dec ecx
    jnz .scheduler_loop

    pop rbp
    ret

; Schedule next task (priority-based)
schedule_next_task:
    push rbp
    mov rbp, rsp

    ; Find highest priority ready task
    mov ecx, [task_ready_count]
    xor eax, eax                ; Best task ID
    mov edx, 0xFFFFFFFF         ; Best priority (lowest number)

.find_best:
    cmp ecx, 0
    jle .scheduling_done

    ; Get task ID from ready queue
    mov ebx, [task_ready_queue + ecx * 4 - 4]

    ; Get task priority
    mov edi, tcb_size
    mul ebx, edi
    mov esi, task_control_blocks
    add esi, eax
    mov edi, [esi + tcb_priority_offset]

    ; Compare with best priority
    cmp edi, edx
    jge .not_better

    ; Found better priority
    mov eax, ebx                ; Task ID
    mov edx, edi                ; Priority

.not_better:
    dec ecx
    jmp .find_best

.scheduling_done:
    ; Set current task
    mov [current_task_id], eax

    pop rbp
    ret

; Test priority scheduling
test_priority_scheduling:
    push rbp
    mov rbp, rsp

    ; This would demonstrate how higher priority tasks
    ; preempt lower priority ones

    pop rbp
    ret

; Test preemption
test_preemption:
    push rbp
    mov rbp, rsp

    ; This would demonstrate task preemption mechanisms

    pop rbp
    ret

; Task 1 entry point (High priority)
task1_entry:
    ; Task 1 implementation
    ; In a real RTOS, this would be a separate function
    ret

; Task 2 entry point (Medium priority)
task2_entry:
    ; Task 2 implementation
    ret

; Task 3 entry point (Low priority)
task3_entry:
    ; Task 3 implementation
    ret

; Task 4 entry point (Medium priority)
task4_entry:
    ; Task 4 implementation
    ret
