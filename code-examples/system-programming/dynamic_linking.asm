section .data
    msg db 'Hello from dynamically linked function!', 10, 0
    msg_len equ $ - msg - 1

section .text
    global _start

extern printf  ; External function from libc

_start:
    ; Call the external printf function
    mov rdi, msg
    call printf

    ; Exit program
    mov rax, 60     ; sys_exit
    mov rdi, 0      ; exit status
    syscall

; Note: This example requires linking with libc
; Compilation instructions:
; nasm -f elf64 dynamic_linking.asm -o dynamic_linking.o
; ld dynamic_linking.o -lc --dynamic-linker /lib64/ld-linux-x86-64.so.2 -o dynamic_linking
