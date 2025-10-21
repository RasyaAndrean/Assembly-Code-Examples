; debugging_techniques.asm - Advanced debugging techniques in assembly
; This program demonstrates various debugging methods and tools for assembly language development

section .data
    msg_start db "=== Advanced Debugging Techniques Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_breakpoint db "Reached breakpoint - inspect registers now", 10, 0
    msg_bp_len equ $ - msg_breakpoint

    msg_watchpoint db "Watchpoint triggered - memory access detected", 10, 0
    msg_wp_len equ $ - msg_watchpoint

    msg_conditional db "Conditional breakpoint triggered", 10, 0
    msg_cb_len equ $ - msg_conditional

    msg_done db "Debugging demo completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Data for memory watchpoints
    watched_data dq 0x123456789ABCDEF0
    counter dd 0

section .bss
    buffer resb 256

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, msg_start  ; message
    mov rdx, msg_len    ; length
    syscall

    ; === BREAKPOINT DEMO ===
    ; Set a breakpoint here to inspect initial state
    mov r8, 0xDEADBEEF
    mov r9, 0xC0FFEE

breakpoint_demo:
    ; This is where you would typically set a breakpoint
    ; In GDB: break breakpoint_demo
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_breakpoint
    mov rdx, msg_bp_len
    syscall

    ; Inspect registers at this point
    mov r10, r8
    mov r11, r9
    add r10, r11

    ; === WATCHPOINT DEMO ===
    ; Watch the watched_data variable for changes
watchpoint_demo:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_watchpoint
    mov rdx, msg_wp_len
    syscall

    ; Access and modify watched data
    mov rax, [watched_data]
    xor rax, 0xFFFFFFFFFFFFFFFF
    mov [watched_data], rax

    ; === CONDITIONAL BREAKPOINT DEMO ===
    ; This loop demonstrates conditional breakpoints
conditional_demo:
    mov ecx, 10         ; Loop counter

.cond_loop:
    ; In GDB, you could set: break .cond_loop if rcx==5
    mov rax, 1
    cmp ecx, 5
    jne .skip_msg

    ; Only print message when counter equals 5
    mov rdi, 1
    mov rsi, msg_conditional
    mov rdx, msg_cb_len
    syscall

.skip_msg:
    ; Modify counter variable
    inc dword [counter]

    dec ecx
    jnz .cond_loop

    ; === STACK TRACE DEMO ===
stack_trace_demo:
    ; Function call to demonstrate stack tracing
    call sample_function

    ; === MEMORY DUMP DEMO ===
memory_dump_demo:
    ; Demonstrate examining memory contents
    lea rsi, [watched_data]
    lea rdi, [buffer]
    mov rcx, 8          ; 8 bytes to copy

.copy_loop:
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    dec rcx
    jnz .copy_loop

    ; === REGISTER INSPECTION DEMO ===
register_inspection:
    ; Perform calculations to observe flag changes
    mov rax, 0xFFFFFFFF
    add rax, 1          ; This will set carry flag
    sub rax, 5          ; This will clear carry flag
    cmp rax, 0          ; This will set zero flag

    ; === FINAL MESSAGE ===
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_done
    mov rdx, msg_done_len
    syscall

    ; Exit program
    mov rax, 60         ; sys_exit
    mov rdi, 0          ; exit status
    syscall

; Sample function to demonstrate stack traces
sample_function:
    push rbp
    mov rbp, rsp

    ; Simple calculation
    mov rax, 42
    mov rbx, 18
    add rax, rbx

    pop rbp
    ret
