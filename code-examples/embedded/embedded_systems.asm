; embedded_systems.asm - Embedded systems programming concepts
; This program demonstrates embedded systems programming techniques in assembly

section .data
    msg_start db "=== Embedded Systems Programming Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_init db "Initializing embedded system...", 10, 0
    msg_init_len equ $ - msg_init

    msg_sensor db "Reading sensor data...", 10, 0
    msg_sensor_len equ $ - msg_sensor

    msg_process db "Processing sensor data...", 10, 0
    msg_process_len equ $ - msg_process

    msg_control db "Adjusting control outputs...", 10, 0
    msg_control_len equ $ - msg_control

    msg_power db "Managing power states...", 10, 0
    msg_power_len equ $ - msg_power

    msg_done db "Embedded system cycle completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Simulated sensor data
    sensor_data dd 0
    control_output dd 0
    power_state dd 1  ; 1 = active, 0 = sleep

    ; Configuration data
    threshold dd 500
    min_value dd 0
    max_value dd 1023

section .bss
    processed_data resd 1
    cycle_count resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    mov rsi, msg_start      ; message
    mov rdx, msg_len        ; length
    syscall

    ; Initialize system
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_init
    mov rdx, msg_init_len
    syscall

    call initialize_system

    ; Main embedded loop (simulate 5 cycles)
    mov dword [cycle_count], 5

.main_loop:
    ; Read sensors
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_sensor
    mov rdx, msg_sensor_len
    syscall

    call read_sensors

    ; Process data
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_process
    mov rdx, msg_process_len
    syscall

    call process_data

    ; Control outputs
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_control
    mov rdx, msg_control_len
    syscall

    call control_outputs

    ; Power management
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_power
    mov rdx, msg_power_len
    syscall

    call power_management

    ; Cycle completion
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_done
    mov rdx, msg_done_len
    syscall

    ; Decrement cycle counter
    dec dword [cycle_count]
    jnz .main_loop

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall

; Initialize embedded system
initialize_system:
    push rbp
    mov rbp, rsp

    ; Initialize hardware registers (simulated)
    mov dword [sensor_data], 0
    mov dword [control_output], 0
    mov dword [power_state], 1

    ; Set initial cycle count
    mov dword [cycle_count], 0

    pop rbp
    ret

; Read sensor data (simulated)
read_sensors:
    push rbp
    mov rbp, rsp

    ; Simulate reading from ADC or other sensors
    ; In real embedded systems, this would interface with hardware

    ; Generate pseudo-random sensor value
    mov eax, [cycle_count]
    imul eax, 1103515245
    add eax, 12345
    and eax, 0x7fffffff
    mov edx, 0
    mov ebx, 1024
    div ebx
    mov [sensor_data], edx

    pop rbp
    ret

; Process sensor data
process_data:
    push rbp
    mov rbp, rsp

    ; Get sensor data
    mov eax, [sensor_data]

    ; Apply simple filtering (moving average simulation)
    mov ebx, [processed_data]
    add eax, ebx
    shr eax, 1              ; Average with previous value
    mov [processed_data], eax

    ; Apply threshold detection
    mov ebx, [threshold]
    cmp eax, ebx
    jl .below_threshold

    ; Above threshold - set control flag
    mov dword [control_output], 1
    jmp .processing_done

.below_threshold:
    ; Below threshold - clear control flag
    mov dword [control_output], 0

.processing_done:
    pop rbp
    ret

; Control outputs based on processed data
control_outputs:
    push rbp
    mov rbp, rsp

    ; Check control output flag
    mov eax, [control_output]
    test eax, eax
    jz .control_off

.control_on:
    ; Activate control output (e.g., turn on LED, activate motor)
    ; In real systems, this would set hardware registers
    jmp .control_done

.control_off:
    ; Deactivate control output
    ; In real systems, this would clear hardware registers

.control_done:
    pop rbp
    ret

; Power management
power_management:
    push rbp
    mov rbp, rsp

    ; Simple power management based on activity
    mov eax, [processed_data]
    test eax, eax
    jz .low_activity

.high_activity:
    ; Maintain active power state
    mov dword [power_state], 1
    jmp .power_done

.low_activity:
    ; Consider entering sleep mode
    mov ebx, [cycle_count]
    test ebx, ebx
    jz .enter_sleep
    jmp .power_done

.enter_sleep:
    ; Enter sleep mode to save power
    mov dword [power_state], 0

.power_done:
    pop rbp
    ret
