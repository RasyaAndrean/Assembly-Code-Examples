; advanced_memory_management.asm - Advanced memory management techniques
; This program demonstrates sophisticated memory management concepts in assembly

section .data
    msg_start db "=== Advanced Memory Management Demo ===", 10, 0
    msg_len equ $ - msg_start

    msg_init db "Initializing memory manager...", 10, 0
    msg_init_len equ $ - msg_init

    msg_pool db "Creating memory pools...", 10, 0
    msg_pool_len equ $ - msg_pool

    msg_alloc db "Testing memory allocation...", 10, 0
    msg_alloc_len equ $ - msg_alloc

    msg_fragment db "Demonstrating fragmentation handling...", 10, 0
    msg_fragment_len equ $ - msg_fragment

    msg_gc db "Performing garbage collection...", 10, 0
    msg_gc_len equ $ - msg_gc

    msg_done db "Advanced memory management completed", 10, 0
    msg_done_len equ $ - msg_done

    ; Memory pool configuration
    pool_size equ 65536         ; 64KB pool
    block_size_small equ 32     ; Small blocks
    block_size_medium equ 128   ; Medium blocks
    block_size_large equ 512    ; Large blocks

    ; Memory statistics
    total_allocated dd 0
    total_freed dd 0
    fragmentation_level dd 0

section .bss
    ; Memory pools
    memory_pool resb pool_size
    pool_bitmap resb (pool_size / 8)  ; 1 bit per 8 bytes

    ; Block management
    small_blocks resd (pool_size / block_size_small)
    medium_blocks resd (pool_size / block_size_medium)
    large_blocks resd (pool_size / block_size_large)

    ; Free lists
    small_free_list resd (pool_size / block_size_small)
    medium_free_list resd (pool_size / block_size_medium)
    large_free_list resd (pool_size / block_size_large)

    ; Counters
    small_free_count resd 1
    medium_free_count resd 1
    large_free_count resd 1

section .text
    global _start

_start:
    ; Print welcome message
    mov rax, 1                  ; sys_write
    mov rdi, 1                  ; stdout
    mov rsi, msg_start          ; message
    mov rdx, msg_len            ; length
    syscall

    ; Initialize memory manager
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_init
    mov rdx, msg_init_len
    syscall

    call initialize_memory_manager

    ; Create memory pools
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_pool
    mov rdx, msg_pool_len
    syscall

    call create_memory_pools

    ; Test memory allocation
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_alloc
    mov rdx, msg_alloc_len
    syscall

    call test_memory_allocation

    ; Demonstrate fragmentation handling
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_fragment
    mov rdx, msg_fragment_len
    syscall

    call demonstrate_fragmentation_handling

    ; Perform garbage collection
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_gc
    mov rdx, msg_gc_len
    syscall

    call perform_garbage_collection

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

; Initialize memory manager
initialize_memory_manager:
    push rbp
    mov rbp, rsp

    ; Initialize statistics
    mov dword [total_allocated], 0
    mov dword [total_freed], 0
    mov dword [fragmentation_level], 0

    ; Clear pool bitmap
    mov rdi, pool_bitmap
    mov rcx, (pool_size / 8)
    xor eax, eax
    rep stosb

    pop rbp
    ret

; Create memory pools
create_memory_pools:
    push rbp
    mov rbp, rsp

    ; Initialize small block pool
    mov ecx, (pool_size / block_size_small)
    mov dword [small_free_count], ecx

    ; Initialize free list for small blocks
    mov rdi, small_free_list
    xor eax, eax

.init_small:
    stosd
    inc eax
    cmp eax, ecx
    jl .init_small

    ; Initialize medium block pool
    mov ecx, (pool_size / block_size_medium)
    mov dword [medium_free_count], ecx

    ; Initialize free list for medium blocks
    mov rdi, medium_free_list
    xor eax, eax

.init_medium:
    stosd
    inc eax
    cmp eax, ecx
    jl .init_medium

    ; Initialize large block pool
    mov ecx, (pool_size / block_size_large)
    mov dword [large_free_count], ecx

    ; Initialize free list for large blocks
    mov rdi, large_free_list
    xor eax, eax

.init_large:
    stosd
    inc eax
    cmp eax, ecx
    jl .init_large

    pop rbp
    ret

; Test memory allocation
test_memory_allocation:
    push rbp
    mov rbp, rsp

    ; Allocate small blocks
    mov ecx, 5
.allocate_small:
    push rcx
    call allocate_small_block
    pop rcx
    dec ecx
    jnz .allocate_small

    ; Allocate medium blocks
    mov ecx, 3
.allocate_medium:
    push rcx
    call allocate_medium_block
    pop rcx
    dec ecx
    jnz .allocate_medium

    ; Allocate large blocks
    mov ecx, 1
.allocate_large:
    push rcx
    call allocate_large_block
    pop rcx
    dec ecx
    jnz .allocate_large

    pop rbp
    ret

; Allocate small block
allocate_small_block:
    push rbp
    mov rbp, rsp

    ; Check if free blocks available
    cmp dword [small_free_count], 0
    jle .allocation_failed

    ; Get block from free list
    mov eax, [small_free_count]
    dec eax
    mov ebx, [small_free_list + eax * 4]

    ; Update free count
    dec dword [small_free_count]

    ; Mark as allocated in bitmap
    ; Calculate bitmap position
    mov ecx, block_size_small
    xor edx, edx
    div ecx
    ; eax now contains block number

    ; Set bit in bitmap
    mov ecx, eax
    shr ecx, 3                  ; Divide by 8 to get byte index
    and eax, 7                  ; Get bit position within byte
    mov edx, 1
    shl edx, al                 ; Create bit mask
    or [pool_bitmap + ecx], dl  ; Set bit

    ; Update statistics
    add dword [total_allocated], block_size_small

    jmp .allocation_done

.allocation_failed:
    ; Handle allocation failure
    xor eax, eax                ; Return NULL

.allocation_done:
    pop rbp
    ret

; Allocate medium block
allocate_medium_block:
    push rbp
    mov rbp, rsp

    ; Check if free blocks available
    cmp dword [medium_free_count], 0
    jle .allocation_failed

    ; Get block from free list
    mov eax, [medium_free_count]
    dec eax
    mov ebx, [medium_free_list + eax * 4]

    ; Update free count
    dec dword [medium_free_count]

    ; Mark as allocated in bitmap
    ; Calculate bitmap position
    mov ecx, block_size_medium
    xor edx, edx
    div ecx
    ; eax now contains block number

    ; Set bit in bitmap
    mov ecx, eax
    shr ecx, 3                  ; Divide by 8 to get byte index
    and eax, 7                  ; Get bit position within byte
    mov edx, 1
    shl edx, al                 ; Create bit mask
    or [pool_bitmap + ecx], dl  ; Set bit

    ; Update statistics
    add dword [total_allocated], block_size_medium

    jmp .allocation_done

.allocation_failed:
    ; Handle allocation failure
    xor eax, eax                ; Return NULL

.allocation_done:
    pop rbp
    ret

; Allocate large block
allocate_large_block:
    push rbp
    mov rbp, rsp

    ; Check if free blocks available
    cmp dword [large_free_count], 0
    jle .allocation_failed

    ; Get block from free list
    mov eax, [large_free_count]
    dec eax
    mov ebx, [large_free_list + eax * 4]

    ; Update free count
    dec dword [large_free_count]

    ; Mark as allocated in bitmap
    ; Calculate bitmap position
    mov ecx, block_size_large
    xor edx, edx
    div ecx
    ; eax now contains block number

    ; Set bit in bitmap
    mov ecx, eax
    shr ecx, 3                  ; Divide by 8 to get byte index
    and eax, 7                  ; Get bit position within byte
    mov edx, 1
    shl edx, al                 ; Create bit mask
    or [pool_bitmap + ecx], dl  ; Set bit

    ; Update statistics
    add dword [total_allocated], block_size_large

    jmp .allocation_done

.allocation_failed:
    ; Handle allocation failure
    xor eax, eax                ; Return NULL

.allocation_done:
    pop rbp
    ret

; Demonstrate fragmentation handling
demonstrate_fragmentation_handling:
    push rbp
    mov rbp, rsp

    ; Simulate fragmentation by allocating and freeing blocks
    ; in patterns that create fragmentation

    ; Calculate fragmentation level
    ; This is a simplified calculation
    mov eax, [total_allocated]
    mov ebx, [total_freed]
    add eax, ebx
    mov [fragmentation_level], eax

    pop rbp
    ret

; Perform garbage collection
perform_garbage_collection:
    push rbp
    mov rbp, rsp

    ; In a real implementation, this would:
    ; 1. Mark all reachable objects
    ; 2. Sweep through memory to find unreachable objects
    ; 3. Free unreachable objects
    ; 4. Compact memory to reduce fragmentation

    ; For this demo, we'll just simulate the process

    ; Reset some statistics
    mov dword [total_freed], 0

    pop rbp
    ret
