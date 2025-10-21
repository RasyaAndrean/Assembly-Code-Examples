; memory_management.asm - Memory management example in assembly
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes (Linux only)

section .data
    ; Messages
    start_msg db "Starting memory management example...", 10, 0
    start_msg_len equ $ - start_msg - 1

    heap_init_msg db "Initializing heap...", 10, 0
    heap_init_msg_len equ $ - heap_init_msg - 1

    alloc_msg db "Allocating memory block of size: ", 0
    alloc_msg_len equ $ - alloc_msg - 1

    free_msg db "Freeing memory block at address: ", 0
    free_msg_len equ $ - free_msg - 1

    stats_msg db "Heap statistics:", 10, 0
    stats_msg_len equ $ - stats_msg - 1

    total_msg db "  Total memory: ", 0
    total_msg_len equ $ - total_msg - 1

    used_msg db "  Used memory: ", 0
    used_msg_len equ $ - used_msg - 1

    free_mem_msg db "  Free memory: ", 0
    free_mem_msg_len equ $ - free_mem_msg - 1

    complete_msg db "Memory management example completed!", 10, 0
    complete_msg_len equ $ - complete_msg - 1

    error_msg db "Error: ", 0
    error_msg_len equ $ - error_msg - 1

    newline db 10, 0

    ; Memory block messages
    block_allocated_msg db "Block allocated successfully", 10, 0
    block_allocated_msg_len equ $ - block_allocated_msg - 1

    block_freed_msg db "Block freed successfully", 10, 0
    block_freed_msg_len equ $ - block_freed_msg - 1

section .bss
    ; Simple heap implementation
    heap_start resb 10240       ; 10KB heap space
    heap_end resb 0             ; End marker

    ; Heap metadata
    heap_size resq 1            ; Total heap size
    heap_used resq 1            ; Used memory
    heap_free resq 1            ; Free memory

    ; Memory block tracking
    block_headers resb 256      ; Space for block headers (64 blocks max)
    free_list resq 16           ; Free block list (16 entries)

    ; Test pointers
    test_ptr1 resq 1
    test_ptr2 resq 1
    test_ptr3 resq 1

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

; Function to print a number
; Parameter: RDI = number to print
print_number:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; Handle zero case
    cmp rdi, 0
    jne .convert
    mov byte [rsp], '0'
    mov rax, 1
    jmp .print

.convert:
    mov rax, rdi            ; Number to print
    mov rbx, 10             ; Divisor
    mov rcx, 0              ; Digit counter

.number_loop:
    cmp rax, 0
    je .format
    xor rdx, rdx
    div rbx
    add dl, '0'             ; Convert to ASCII
    push rdx                ; Push digit
    inc rcx
    jmp .number_loop

.format:
    cmp rcx, 0
    je .print_done
    pop rax
    mov [rsp], al
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    mov rdi, 1
    syscall
    dec rcx
    jmp .format

.print:
    mov rsi, rsp
    mov rdx, rax
    mov rax, 1
    mov rdi, 1
    syscall

.print_done:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

; Function to initialize heap
init_heap:
    push rbp
    mov rbp, rsp

    ; Print initialization message
    mov rsi, heap_init_msg
    mov rdx, heap_init_msg_len
    call print_string

    ; Initialize heap metadata
    mov qword [heap_size], 10240    ; 10KB
    mov qword [heap_used], 0
    mov qword [heap_free], 10240

    ; Initialize free list
    mov qword [free_list], heap_start
    mov qword [free_list + 8], 10240  ; Size of first block

    pop rbp
    ret

; Simple malloc implementation
; Parameter: RDI = size requested
; Returns: RAX = pointer to allocated memory or 0 if error
simple_malloc:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx
    push rsi
    push r8
    push r9
    push r10
    push r11

    ; Print allocation message
    mov rsi, alloc_msg
    mov rdx, alloc_msg_len
    call print_string

    mov rdi, rdi            ; Size requested
    call print_number

    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Add header size (16 bytes for metadata)
    add rdi, 16

    ; Align to 8-byte boundary
    add rdi, 7
    and rdi, -8

    ; Search free list for suitable block
    mov rbx, 0              ; Index into free list

.find_block:
    cmp rbx, 16             ; Max entries
    jge .no_memory

    mov rax, [free_list + rbx * 16]     ; Block address
    mov rcx, [free_list + rbx * 16 + 8] ; Block size

    cmp rax, 0              ; Valid block?
    je .next_block

    cmp rcx, rdi            ; Large enough?
    jge .found_block

.next_block:
    inc rbx
    jmp .find_block

.found_block:
    ; Found suitable block
    mov r8, rax             ; Block address
    mov r9, rcx             ; Block size

    ; Check if we need to split the block
    mov r10, r9
    sub r10, rdi            ; Remaining size

    cmp r10, 32             ; Worth splitting? (min 32 bytes)
    jl .use_whole_block

    ; Split block
    mov [r8], rdi           ; Store size in header
    mov qword [r8 + 8], 1   ; Mark as allocated

    ; Update free list entry
    add r8, rdi             ; Point to new free block
    mov [free_list + rbx * 16], r8
    mov [free_list + rbx * 16 + 8], r10

    ; Return pointer to user memory (after header)
    mov rax, r8
    sub rax, rdi
    add rax, 16
    jmp .malloc_done

.use_whole_block:
    ; Use entire block
    mov [r8], r9            ; Store size in header
    mov qword [r8 + 8], 1   ; Mark as allocated

    ; Remove from free list
    mov qword [free_list + rbx * 16], 0
    mov qword [free_list + rbx * 16 + 8], 0

    ; Update heap statistics
    mov rax, [heap_used]
    add rax, r9
    mov [heap_used], rax

    mov rax, [heap_free]
    sub rax, r9
    mov [heap_free], rax

    ; Return pointer to user memory (after header)
    mov rax, r8
    add rax, 16
    jmp .malloc_done

.no_memory:
    ; No suitable block found
    xor rax, rax            ; Return NULL
    jmp .malloc_done

.malloc_done:
    ; Print success message
    mov rsi, block_allocated_msg
    mov rdx, block_allocated_msg_len
    call print_string

    pop r11
    pop r10
    pop r9
    pop r8
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret

; Simple free implementation
; Parameter: RDI = pointer to memory to free
simple_free:
    push rbp
    mov rbp, rsp
    push rbx
    push rcx
    push rdx
    push rsi
    push r8
    push r9
    push r10
    push r11

    ; Print free message
    mov rsi, free_msg
    mov rdx, free_msg_len
    call print_string

    mov rdi, rdi            ; Pointer to free
    call print_number

    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Get header address (16 bytes before user pointer)
    sub rdi, 16

    ; Validate pointer
    cmp rdi, heap_start
    jl .invalid_pointer
    cmp rdi, heap_start
    add rdi, 10240
    jge .invalid_pointer
    sub rdi, 10240          ; Restore rdi

    ; Check if allocated
    cmp qword [rdi + 8], 1
    jne .invalid_pointer

    ; Mark as free
    mov qword [rdi + 8], 0

    ; Get block size
    mov rax, [rdi]          ; Block size

    ; Update heap statistics
    mov rbx, [heap_used]
    sub rbx, rax
    mov [heap_used], rbx

    mov rbx, [heap_free]
    add rbx, rax
    mov [heap_free], rbx

    ; Add to free list
    mov rbx, 0              ; Find empty slot

.find_slot:
    cmp rbx, 16
    jge .free_list_full

    cmp qword [free_list + rbx * 16], 0
    je .found_slot

    inc rbx
    jmp .find_slot

.found_slot:
    mov [free_list + rbx * 16], rdi     ; Block address
    mov [free_list + rbx * 16 + 8], rax ; Block size
    jmp .free_done

.invalid_pointer:
    mov rsi, error_msg
    mov rdx, error_msg_len
    call print_string
    mov rsi, newline
    mov rdx, 1
    call print_string
    jmp .free_done

.free_list_full:
    ; This is a simplified implementation
    ; In a real allocator, we would handle this better
    mov rsi, error_msg
    mov rdx, error_msg_len
    call print_string
    mov rsi, newline
    mov rdx, 1
    call print_string

.free_done:
    ; Print success message
    mov rsi, block_freed_msg
    mov rdx, block_freed_msg_len
    call print_string

    pop r11
    pop r10
    pop r9
    pop r8
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rbp
    ret

; Function to print heap statistics
print_heap_stats:
    push rbp
    mov rbp, rsp

    ; Print statistics header
    mov rsi, stats_msg
    mov rdx, stats_msg_len
    call print_string

    ; Print total memory
    mov rsi, total_msg
    mov rdx, total_msg_len
    call print_string
    mov rdi, [heap_size]
    call print_number
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print used memory
    mov rsi, used_msg
    mov rdx, used_msg_len
    call print_string
    mov rdi, [heap_used]
    call print_number
    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Print free memory
    mov rsi, free_mem_msg
    mov rdx, free_mem_msg_len
    call print_string
    mov rdi, [heap_free]
    call print_number
    mov rsi, newline
    mov rdx, 1
    call print_string

    pop rbp
    ret

; Main function
_start:
    ; Print start message
    mov rsi, start_msg
    mov rdx, start_msg_len
    call print_string

    ; Initialize heap
    call init_heap

    ; Print initial statistics
    call print_heap_stats

    ; Allocate some memory blocks
    mov rdi, 128            ; Request 128 bytes
    call simple_malloc
    mov [test_ptr1], rax    ; Store pointer

    call print_heap_stats

    mov rdi, 256            ; Request 256 bytes
    call simple_malloc
    mov [test_ptr2], rax    ; Store pointer

    call print_heap_stats

    mov rdi, 64             ; Request 64 bytes
    call simple_malloc
    mov [test_ptr3], rax    ; Store pointer

    call print_heap_stats

    ; Free some memory blocks
    mov rdi, [test_ptr1]    ; Free first block
    call simple_free

    call print_heap_stats

    mov rdi, [test_ptr2]    ; Free second block
    call simple_free

    call print_heap_stats

    ; Print completion message
    mov rsi, complete_msg
    mov rdx, complete_msg_len
    call print_string

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
