; system_performance_monitor.asm - System performance monitoring in assembly
; This program demonstrates performance monitoring and system metrics collection

section .data
    msg_start db "=== System Performance Monitor Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_init db "Initializing performance monitor...", 10, 0
    msg_init_len equ $ - msg_init

    msg_cpu db "Monitoring CPU performance...", 10, 0
    msg_cpu_len equ $ - msg_cpu

    msg_memory db "Monitoring memory usage...", 10, 0
    msg_memory_len equ $ - msg_memory

    msg_disk db "Monitoring disk I/O...", 10, 0
    msg_disk_len equ $ - msg_disk

    msg_network db "Monitoring network activity...", 10, 0
    msg_network_len equ $ - msg_network

    msg_report db "Generating performance report...", 10, 0
    msg_report_len equ $ - msg_report

    msg_done db "System performance monitoring completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Performance counters
    cpu_usage dd 0
    memory_usage dd 0
    disk_read_rate dd 0
    disk_write_rate dd 0
    network_rx_rate dd 0
    network_tx_rate dd 0

    ; Historical data
    cpu_history times 10 dd 0
    memory_history times 10 dd 0

    ; Thresholds
    cpu_threshold dd 80         ; 80% CPU usage alert
    memory_threshold dd 90      ; 90% memory usage alert

section .bss
    ; Performance data buffers
    perf_data_buffer resb 1024
    alert_buffer resb 256
    report_buffer resb 2048

    ; Counter registers
    timestamp_counter resq 1
    performance_counter resq 1

    ; Monitoring state
    monitoring_active resb 1
    alert_count resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    mov rsi, msg_start          ; message
    mov rdx, msg_len            ; length
    syscall

    ; Initialize performance monitor
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_init
    mov rdx, msg_init_len
    syscall

    call initialize_performance_monitor

    ; Monitor CPU performance
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_cpu
    mov rdx, msg_cpu_len
    syscall

    call monitor_cpu_performance

    ; Monitor memory usage
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_memory
    mov rdx, msg_memory_len
    syscall

    call monitor_memory_usage

    ; Monitor disk I/O
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_disk
    mov rdx, msg_disk_len
    syscall

    call monitor_disk_io

    ; Monitor network activity
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_network
    mov rdx, msg_network_len
    syscall

    call monitor_network_activity

    ; Generate performance report
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_report
    mov rdx, msg_report_len
    syscall

    call generate_performance_report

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

; Initialize performance monitor
initialize_performance_monitor:
    push rbp
    mov rbp, rsp

    ; Initialize counters
    mov dword [cpu_usage], 0
    mov dword [memory_usage], 0
    mov dword [disk_read_rate], 0
    mov dword [disk_write_rate], 0
    mov dword [network_rx_rate], 0
    mov dword [network_tx_rate], 0

    ; Initialize state
    mov byte [monitoring_active], 1
    mov dword [alert_count], 0

    ; Clear buffers
    mov rdi, perf_data_buffer
    mov rcx, 1024
    xor eax, eax
    rep stosb

    mov rdi, alert_buffer
    mov rcx, 256
    xor eax, eax
    rep stosb

    mov rdi, report_buffer
    mov rcx, 2048
    xor eax, eax
    rep stosb

    pop rbp
    ret

; Monitor CPU performance
monitor_cpu_performance:
    push rbp
    mov rbp, rsp

    ; In a real system, this would read from:
    ; - /proc/stat on Linux
    ; - Performance counters
    ; - CPU performance monitoring units

    ; For this demo, we'll simulate CPU monitoring

    ; Read timestamp counter (RDTSC)
    rdtsc
    mov [timestamp_counter], rax

    ; Simulate CPU usage calculation
    ; In real implementation, this would compare idle vs total time
    mov eax, 45                 ; Simulated CPU usage percentage
    mov [cpu_usage], eax

    ; Update history
    call update_cpu_history

    ; Check for alerts
    call check_cpu_alerts

    pop rbp
    ret

; Update CPU usage history
update_cpu_history:
    push rbp
    mov rbp, rsp

    ; Shift history array
    mov rcx, 9
    mov rsi, cpu_history + 4
    mov rdi, cpu_history
    mov eax, 4
    rep movsd

    ; Add new value
    mov eax, [cpu_usage]
    mov [cpu_history + 36], eax  ; Last element (10th)

    pop rbp
    ret

; Check for CPU alerts
check_cpu_alerts:
    push rbp
    mov rbp, rsp

    ; Compare current CPU usage with threshold
    mov eax, [cpu_usage]
    mov ebx, [cpu_threshold]
    cmp eax, ebx
    jl .no_alert

    ; CPU usage exceeds threshold
    inc dword [alert_count]

    ; Generate alert message
    mov rdi, alert_buffer
    mov rsi, "CPU usage alert: "
    call copy_string

.no_alert:
    pop rbp
    ret

; Monitor memory usage
monitor_memory_usage:
    push rbp
    mov rbp, rsp

    ; In a real system, this would read from:
    ; - /proc/meminfo on Linux
    ; - Memory management subsystem
    ; - Virtual memory statistics

    ; For this demo, we'll simulate memory monitoring

    ; Simulate memory usage calculation
    mov eax, 67                 ; Simulated memory usage percentage
    mov [memory_usage], eax

    ; Update history
    call update_memory_history

    ; Check for alerts
    call check_memory_alerts

    pop rbp
    ret

; Update memory usage history
update_memory_history:
    push rbp
    mov rbp, rsp

    ; Shift history array
    mov rcx, 9
    mov rsi, memory_history + 4
    mov rdi, memory_history
    mov eax, 4
    rep movsd

    ; Add new value
    mov eax, [memory_usage]
    mov [memory_history + 36], eax  ; Last element (10th)

    pop rbp
    ret

; Check for memory alerts
check_memory_alerts:
    push rbp
    mov rbp, rsp

    ; Compare current memory usage with threshold
    mov eax, [memory_usage]
    mov ebx, [memory_threshold]
    cmp eax, ebx
    jl .no_alert

    ; Memory usage exceeds threshold
    inc dword [alert_count]

    ; Generate alert message
    mov rdi, alert_buffer
    mov rsi, "Memory usage alert: "
    call copy_string

.no_alert:
    pop rbp
    ret

; Monitor disk I/O
monitor_disk_io:
    push rbp
    mov rbp, rsp

    ; In a real system, this would read from:
    ; - /proc/diskstats on Linux
    ; - Block device statistics
    ; - I/O performance counters

    ; For this demo, we'll simulate disk I/O monitoring

    ; Simulate disk read/write rates
    mov eax, 1250               ; Simulated read rate (KB/s)
    mov [disk_read_rate], eax

    mov eax, 875                ; Simulated write rate (KB/s)
    mov [disk_write_rate], eax

    pop rbp
    ret

; Monitor network activity
monitor_network_activity:
    push rbp
    mov rbp, rsp

    ; In a real system, this would read from:
    ; - /proc/net/dev on Linux
    ; - Network interface statistics
    ; - Socket statistics

    ; For this demo, we'll simulate network monitoring

    ; Simulate network rx/tx rates
    mov eax, 5400               ; Simulated receive rate (KB/s)
    mov [network_rx_rate], eax

    mov eax, 3200               ; Simulated transmit rate (KB/s)
    mov [network_tx_rate], eax

    pop rbp
    ret

; Generate performance report
generate_performance_report:
    push rbp
    mov rbp, rsp

    ; Generate a comprehensive performance report
    ; In a real implementation, this would include:
    ; - Current metrics
    ; - Historical trends
    ; - Alert summaries
    ; - Recommendations

    ; For this demo, we'll simulate report generation

    mov rdi, report_buffer

    ; Add header
    mov rsi, "=== SYSTEM PERFORMANCE REPORT ==="
    call copy_string
    call add_newline

    ; Add CPU information
    mov rsi, "CPU Usage: "
    call copy_string
    mov eax, [cpu_usage]
    call append_number
    mov rsi, "%"
    call copy_string
    call add_newline

    ; Add memory information
    mov rsi, "Memory Usage: "
    call copy_string
    mov eax, [memory_usage]
    call append_number
    mov rsi, "%"
    call copy_string
    call add_newline

    ; Add disk I/O information
    mov rsi, "Disk Read Rate: "
    call copy_string
    mov eax, [disk_read_rate]
    call append_number
    mov rsi, " KB/s"
    call copy_string
    call add_newline

    mov rsi, "Disk Write Rate: "
    call copy_string
    mov eax, [disk_write_rate]
    call append_number
    mov rsi, " KB/s"
    call copy_string
    call add_newline

    ; Add network information
    mov rsi, "Network RX Rate: "
    call copy_string
    mov eax, [network_rx_rate]
    call append_number
    mov rsi, " KB/s"
    call copy_string
    call add_newline

    mov rsi, "Network TX Rate: "
    call copy_string
    mov eax, [network_tx_rate]
    call append_number
    mov rsi, " KB/s"
    call copy_string
    call add_newline

    ; Add alert information
    mov rsi, "Alerts Generated: "
    call copy_string
    mov eax, [alert_count]
    call append_number
    call add_newline

    pop rbp
    ret

; Helper function to copy string
copy_string:
    push rbp
    mov rbp, rsp

.copy_loop:
    lodsb                       ; Load byte from [rsi] into al
    test al, al                 ; Check for null terminator
    jz .copy_done
    stosb                       ; Store byte to [rdi]
    jmp .copy_loop

.copy_done:
    pop rbp
    ret

; Helper function to add newline
add_newline:
    push rbp
    mov rbp, rsp

    mov al, 10                  ; Newline character
    stosb

    pop rbp
    ret

; Helper function to append number
append_number:
    push rbp
    mov rbp, rsp

    ; Convert number to string and append
    ; Simplified implementation for demo

    ; Handle zero case
    test eax, eax
    jnz .not_zero
    mov al, '0'
    stosb
    jmp .append_done

.not_zero:
    ; For this demo, we'll just add a placeholder
    mov al, 'X'
    stosb

.append_done:
    pop rbp
    ret
