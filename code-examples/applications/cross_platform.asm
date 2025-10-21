; cross_platform.asm - Cross-platform assembly programming
; This program demonstrates techniques for writing portable assembly code

section .data
    ; Platform-specific messages
    msg_linux db "Running on Linux system", 10, 0
    msg_linux_len equ $ - msg_linux

    msg_windows db "Running on Windows system", 10, 0
    msg_windows_len equ $ - msg_windows

    msg_unknown db "Running on unknown system", 10, 0
    msg_unknown_len equ $ - msg_unknown

    msg_features db "=== Cross-Platform Features Demo ===", 10, 0
    msg_features_len equ $ - msg_features

    msg_detected db "Detected platform: ", 0
    msg_detected_len equ $ - msg_detected

    msg_line db "----------------------------------------", 10, 0
    msg_line_len equ $ - msg_line

    ; File operation messages
    msg_file_open db "Opening file using platform-appropriate method...", 10, 0
    msg_file_open_len equ $ - msg_file_open

    msg_file_success db "File operation successful", 10, 0
    msg_file_success_len equ $ - msg_file_success

    ; Threading messages
    msg_thread db "Creating thread using platform-appropriate API...", 10, 0
    msg_thread_len equ $ - msg_thread

    ; Memory management messages
    msg_memory db "Allocating memory using platform-appropriate method...", 10, 0
    msg_memory_len equ $ - msg_memory

    ; Timing messages
    msg_timing db "Measuring time using platform-appropriate API...", 10, 0
    msg_timing_len equ $ - msg_timing

    ; Done message
    msg_done db "Cross-platform demo completed", 10, 0
    msg_done_len equ $ - msg_done

section .bss
    platform_id resd 1          ; 1=Linux, 2=Windows, 0=Unknown
    file_handle resq 1
    thread_id resq 1
    memory_ptr resq 1

section .text
    global _start

_start:
    ; Print features header
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_features
    mov rdx, msg_features_len
    syscall

    ; Detect platform
    call detect_platform

    ; Print platform detection result
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_detected
    mov rdx, msg_detected_len
    syscall

    ; Print platform-specific message
    mov eax, [platform_id]
    cmp eax, 1
    je .linux_platform
    cmp eax, 2
    je .windows_platform
    jmp .unknown_platform

.linux_platform:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_linux
    mov rdx, msg_linux_len
    syscall
    jmp .continue_demo

.windows_platform:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_windows
    mov rdx, msg_windows_len
    syscall
    jmp .continue_demo

.unknown_platform:
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_unknown
    mov rdx, msg_unknown_len
    syscall

.continue_demo:
    ; Print separator
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_line
    mov rdx, msg_line_len
    syscall

    ; Demonstrate cross-platform file operations
    call cross_platform_file_ops

    ; Demonstrate cross-platform threading
    call cross_platform_threading

    ; Demonstrate cross-platform memory management
    call cross_platform_memory

    ; Demonstrate cross-platform timing
    call cross_platform_timing

    ; Print completion message
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_done
    mov rdx, msg_done_len
    syscall

    ; Exit program
    mov rax, 60
    mov rdi, 0
    syscall

; Detect current platform
detect_platform:
    push rbp
    mov rbp, rsp

    ; On Linux, we can check for specific system calls
    ; On Windows, we would need different detection methods
    ; For this demo, we'll assume Linux since we're using Linux syscalls

    ; Try a Linux-specific syscall
    mov rax, 63                 ; getuid syscall (Linux-specific)
    syscall

    ; If we get here without error, we're likely on Linux
    mov dword [platform_id], 1  ; Linux

    pop rbp
    ret

; Cross-platform file operations
cross_platform_file_ops:
    push rbp
    mov rbp, rsp

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_file_open
    mov rdx, msg_file_open_len
    syscall

    ; Platform-specific implementation would go here
    ; Linux: use open() syscall
    ; Windows: use CreateFile() API

    ; For demo purposes, just simulate success
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_file_success
    mov rdx, msg_file_success_len
    syscall

    pop rbp
    ret

; Cross-platform threading
cross_platform_threading:
    push rbp
    mov rbp, rsp

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_thread
    mov rdx, msg_thread_len
    syscall

    ; Platform-specific implementation would go here
    ; Linux: use pthread_create()
    ; Windows: use CreateThread()

    pop rbp
    ret

; Cross-platform memory management
cross_platform_memory:
    push rbp
    mov rbp, rsp

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_memory
    mov rdx, msg_memory_len
    syscall

    ; Platform-specific implementation would go here
    ; Linux: use mmap() or brk()
    ; Windows: use VirtualAlloc()

    pop rbp
    ret

; Cross-platform timing
cross_platform_timing:
    push rbp
    mov rbp, rsp

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_timing
    mov rdx, msg_timing_len
    syscall

    ; Platform-specific implementation would go here
    ; Linux: use clock_gettime()
    ; Windows: use QueryPerformanceCounter()

    pop rbp
    ret
