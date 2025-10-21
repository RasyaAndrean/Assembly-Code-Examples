; bootloader.asm - Simple bootloader implementation
; This program demonstrates bootloader concepts and low-level system initialization

section .data
    msg_boot db "Simple Bootloader v1.0", 13, 10, 0
    msg_boot_len equ $ - msg_boot

    msg_init db "Initializing system...", 13, 10, 0
    msg_init_len equ $ - msg_init

    msg_gdt db "Setting up GDT...", 13, 10, 0
    msg_gdt_len equ $ - msg_gdt

    msg_pm db "Entering Protected Mode...", 13, 10, 0
    msg_pm_len equ $ - msg_pm

    msg_done db "Boot process completed", 13, 10, 0
    msg_done_len equ $ - msg_done

    ; GDT descriptor
    gdt_start:
        ; Null descriptor
        dq 0

        ; Code segment descriptor
        dw 0xFFFF           ; Limit (bits 0-15)
        dw 0x0000           ; Base (bits 0-15)
        db 0x00             ; Base (bits 16-23)
        db 10011010b        ; Access byte (present, ring 0, code segment, executable, direction/conforming, readable)
        db 11001111b        ; Flags and limit (bits 16-19)
        db 0x00             ; Base (bits 24-31)

        ; Data segment descriptor
        dw 0xFFFF           ; Limit (bits 0-15)
        dw 0x0000           ; Base (bits 0-15)
        db 0x00             ; Base (bits 16-23)
        db 10010010b        ; Access byte (present, ring 0, data segment, expand up, writable)
        db 11001111b        ; Flags and limit (bits 16-19)
        db 0x00             ; Base (bits 24-31)

    gdt_end:

    ; GDT descriptor
    gdt_descriptor:
        dw gdt_end - gdt_start - 1  ; Size of GDT
        dd gdt_start                ; Address of GDT

section .bss
    boot_status resb 1

section .text
    global _start

_start:
    ; Set up segments
    mov ax, 0x0000
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00          ; Set up stack

    ; Print boot message
    mov si, msg_boot
    call print_string

    ; Initialize system
    mov si, msg_init
    call print_string

    call initialize_hardware

    ; Set up GDT
    mov si, msg_gdt
    call print_string

    call setup_gdt

    ; Enter protected mode
    mov si, msg_pm
    call print_string

    call enter_protected_mode

    ; Boot process completed
    mov si, msg_done
    call print_string

    ; Halt system
    cli                     ; Clear interrupts
    hlt                     ; Halt processor

; Print null-terminated string
print_string:
    pusha

.print_char:
    lodsb                   ; Load byte from SI into AL
    test al, al             ; Check for null terminator
    jz .print_done          ; If zero, we're done

    mov ah, 0x0E            ; BIOS teletype function
    mov bh, 0x00            ; Page number
    mov bl, 0x07            ; Text attribute
    int 0x10                ; Call BIOS interrupt

    jmp .print_char

.print_done:
    popa
    ret

; Initialize hardware (simulated)
initialize_hardware:
    push bp
    mov bp, sp

    ; Initialize basic hardware components
    ; In a real bootloader, this would include:
    ; - Setting up CPU registers
    ; - Initializing memory controller
    ; - Configuring cache settings
    ; - Setting up interrupt controllers

    ; For this demo, we'll just set a status flag
    mov byte [boot_status], 1

    pop bp
    ret

; Set up Global Descriptor Table
setup_gdt:
    push bp
    mov bp, sp

    ; Load GDT descriptor
    lgdt [gdt_descriptor]

    pop bp
    ret

; Enter protected mode
enter_protected_mode:
    push bp
    mov bp, sp

    ; Disable interrupts
    cli

    ; Enable A20 line (simplified)
    in al, 0x92
    or al, 2
    out 0x92, al

    ; Set PE bit in CR0
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    ; Far jump to flush CPU pipeline and enter protected mode
    jmp 0x08:protected_mode_init

    pop bp
    ret

; Protected mode initialization
protected_mode_init:
    ; Set up segment registers for protected mode
    mov ax, 0x10            ; Data segment selector
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    ; Set up stack in protected mode
    mov esp, 0x90000        ; Stack pointer

    ; Continue with protected mode initialization
    ; In a real bootloader, this would load the kernel
    ; and transfer control to it

    ret

; Pad to 512 bytes with boot signature
times 510-($-$$) db 0
dw 0xAA55               ; Boot signature
