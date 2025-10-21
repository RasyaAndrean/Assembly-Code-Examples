; hardware_interfacing.asm - Direct hardware interfacing techniques
; This program demonstrates low-level hardware manipulation in assembly

section .data
    msg_start db "=== Hardware Interfacing Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_port db "Accessing I/O ports...", 10, 0
    msg_port_len equ $ - msg_port

    msg_memory db "Accessing memory-mapped I/O...", 10, 0
    msg_memory_len equ $ - msg_memory

    msg_interrupt db "Setting up interrupt handlers...", 10, 0
    msg_interrupt_len equ $ - msg_interrupt

    msg_dma db "Configuring DMA transfers...", 10, 0
    msg_dma_len equ $ - msg_dma

    msg_timer db "Programming timer hardware...", 10, 0
    msg_timer_len equ $ - msg_timer

    msg_done db "Hardware interfacing completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Simulated hardware registers
    io_port_base equ 0x3F8      ; Serial port base address
    mmio_base equ 0xFE000000    ; Memory-mapped I/O base
    timer_reg equ 0x40          ; Timer register

    ; Configuration data
    baud_rate_divisor dw 12     ; For 9600 baud at 1.8432 MHz
    data_bits db 8
    stop_bits db 1
    parity db 0                 ; 0=None, 1=Odd, 2=Even

section .bss
    port_status resb 1
    mmio_data resd 1
    timer_value resd 1
    dma_buffer resb 256

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    mov rsi, msg_start          ; message
    mov rdx, msg_len            ; length
    syscall

    ; Access I/O ports
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_port
    mov rdx, msg_port_len
    syscall

    call access_io_ports

    ; Access memory-mapped I/O
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_memory
    mov rdx, msg_memory_len
    syscall

    call access_mmio

    ; Set up interrupt handlers
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_interrupt
    mov rdx, msg_interrupt_len
    syscall

    call setup_interrupts

    ; Configure DMA
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_dma
    mov rdx, msg_dma_len
    syscall

    call configure_dma

    ; Program timer hardware
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_timer
    mov rdx, msg_timer_len
    syscall

    call program_timer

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

; Access I/O ports (simulated)
access_io_ports:
    push rbp
    mov rbp, rsp

    ; In real systems, we would use IN and OUT instructions
    ; For this demo, we'll simulate the operations

    ; Configure serial port (simulated)
    ; Set baud rate
    mov dx, io_port_base        ; Line Control Register
    add dx, 3
    mov al, 0x80                ; Enable DLAB to set baud rate
    ; out dx, al               ; In real hardware: out dx, al

    mov dx, io_port_base        ; Divisor Latch Low
    mov ax, [baud_rate_divisor]
    ; out dx, al               ; In real hardware: out dx, al

    mov dx, io_port_base        ; Line Control Register
    add dx, 3
    mov al, 0x03                ; 8 data bits, 1 stop bit, no parity
    ; out dx, al               ; In real hardware: out dx, al

    ; Read port status
    mov dx, io_port_base
    add dx, 5                   ; Line Status Register
    ; in al, dx                ; In real hardware: in al, dx
    mov [port_status], al       ; Store simulated status

    pop rbp
    ret

; Access memory-mapped I/O (simulated)
access_mmio:
    push rbp
    mov rbp, rsp

    ; In real systems, we would directly access memory addresses
    ; For this demo, we'll simulate the operations

    ; Write to memory-mapped register
    mov rax, mmio_base          ; Device control register
    mov ebx, 0x01               ; Enable device
    ; mov [rax], ebx            ; In real hardware: mov [rax], ebx

    ; Read from memory-mapped register
    mov rax, mmio_base
    add rax, 4                  ; Device status register
    ; mov ebx, [rax]            ; In real hardware: mov ebx, [rax]
    mov [mmio_data], ebx        ; Store simulated data

    pop rbp
    ret

; Set up interrupt handlers (simulated)
setup_interrupts:
    push rbp
    mov rbp, rsp

    ; In real systems, we would:
    ; 1. Set up Interrupt Descriptor Table (IDT)
    ; 2. Configure interrupt controller
    ; 3. Enable interrupts

    ; For this demo, we'll simulate the setup

    ; Install interrupt handler (simulated)
    ; This would normally involve setting up IDT entries
    ; and configuring the interrupt controller

    ; Enable interrupts
    ; sti                      ; In real hardware: sti

    pop rbp
    ret

; Configure DMA (simulated)
configure_dma:
    push rbp
    mov rbp, rsp

    ; In real systems, we would:
    ; 1. Set up DMA controller registers
    ; 2. Configure transfer parameters
    ; 3. Enable DMA channel

    ; For this demo, we'll simulate the configuration

    ; Set up DMA transfer
    mov rax, dma_buffer         ; Source address
    mov rbx, mmio_base          ; Destination address
    mov rcx, 256                ; Transfer count

    ; Configure DMA controller (simulated)
    ; This would normally involve writing to DMA controller registers

    pop rbp
    ret

; Program timer hardware (simulated)
program_timer:
    push rbp
    mov rbp, rsp

    ; In real systems, we would:
    ; 1. Configure timer control registers
    ; 2. Set timer count values
    ; 3. Enable timer interrupts

    ; For this demo, we'll simulate the programming

    ; Set timer value
    mov eax, 1000               ; 1000 ticks
    mov [timer_value], eax

    ; Configure timer (simulated)
    mov dx, timer_reg           ; Timer control register
    mov al, 0x36                ; Channel 0, LSB first, mode 3, binary
    ; out dx, al               ; In real hardware: out dx, al

    ; Set timer count (simulated)
    mov dx, timer_reg           ; Timer count register
    mov eax, [timer_value]
    ; out dx, al               ; In real hardware: out dx, al (LSB)
    ; shr eax, 8
    ; out dx, al               ; In real hardware: out dx, al (MSB)

    pop rbp
    ret
