; benchmark.asm - Performance benchmarking example
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    title_msg db "Performance Benchmarking Results", 10, 0
    title_len equ $ - title_msg - 1

    separator db "================================", 10, 0
    separator_len equ $ - separator - 1

    test1_msg db "Test 1 - Integer Addition (10M operations): ", 0
    test1_len equ $ - test1_msg - 1

    test2_msg db "Test 2 - Memory Copy (1MB region): ", 0
    test2_len equ $ - test2_msg - 1

    test3_msg db "Test 3 - Bubble Sort (1000 elements): ", 0
    test3_len equ $ - test3_msg - 1

    result_msg db "Time taken: ", 0
    result_len equ $ - result_msg - 1

    microseconds_msg db " microseconds", 10, 0
    microseconds_len equ $ - microseconds_msg - 1

    newline db 10, 0

    ; Test data
    array times 1000 dq 0   ; Array for sorting test
    source_data times 262144 db 0  ; 256KB source data
    dest_data times 262144 db 0    ; 256KB destination data

section .text
    global _start

; Function to get high precision timestamp
; Returns: RAX = timestamp in microseconds
get_timestamp:
    ; Use gettimeofday syscall (not available on all systems)
    ; For simplicity, we'll use rdtsc instruction
    rdtsc                   ; Read time-stamp counter
    shl rdx, 32             ; Shift high 32 bits
    or rax, rdx             ; Combine into 64-bit value
    ret

; Function to perform integer addition benchmark
; Returns: RAX = time taken in CPU cycles
benchmark_addition:
    push rbx
    push rcx
    push rdx

    ; Get start time
    rdtsc
    mov rbx, rax            ; Save start time

    ; Perform 10 million additions
    mov rcx, 10000000       ; Loop counter
    xor rax, rax            ; Clear RAX
    xor rdx, rdx            ; Clear RDX

.add_loop:
    add rax, rdx            ; Perform addition
    inc rdx                 ; Increment second operand
    loop .add_loop          ; Decrement RCX and jump if not zero

    ; Get end time
    rdtsc
    sub rax, rbx            ; Calculate elapsed time

    pop rdx
    pop rcx
    pop rbx
    ret

; Function to perform memory copy benchmark
; Returns: RAX = time taken in CPU cycles
benchmark_memory_copy:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; Initialize source data with pattern
    mov rsi, source_data    ; Source address
    mov rcx, 262144         ; 256KB
    mov al, 0x55            ; Pattern byte

.init_loop:
    mov [rsi], al           ; Store pattern byte
    inc rsi                 ; Next byte
    loop .init_loop

    ; Get start time
    rdtsc
    mov rbx, rax            ; Save start time

    ; Copy 256KB of data
    mov rsi, source_data    ; Source address
    mov rdi, dest_data      ; Destination address
    mov rcx, 262144         ; 256KB
    rep movsb               ; Copy memory

    ; Get end time
    rdtsc
    sub rax, rbx            ; Calculate elapsed time

    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to perform bubble sort benchmark
; Returns: RAX = time taken in CPU cycles
benchmark_bubble_sort:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    push r8
    push r9
    push r10
    push r11

    ; Initialize array with reverse sorted data
    mov rsi, array          ; Array address
    mov rcx, 1000           ; Element count
    mov rax, 1000           ; Starting value

.init_loop:
    mov [rsi], rax          ; Store value
    add rsi, 8              ; Next element
    dec rax                 ; Decrement value
    loop .init_loop

    ; Get start time
    rdtsc
    mov rbx, rax            ; Save start time

    ; Bubble sort implementation
    mov r8, 1000            ; Outer loop counter (n)

.outer_loop:
    cmp r8, 1               ; If n <= 1, done
    jle .sort_done

    mov r9, 1               ; Inner loop counter (i)
    mov r10, array          ; Array base address
    add r10, 8              ; Point to second element

.inner_loop:
    cmp r9, r8              ; If i >= n, end inner loop
    jge .outer_loop_end

    ; Compare adjacent elements
    mov r11, [r10 - 8]      ; Load array[i-1]
    mov rax, [r10]          ; Load array[i]
    cmp r11, rax            ; Compare array[i-1] and array[i]
    jle .no_swap            ; If array[i-1] <= array[i], no swap

    ; Swap elements
    mov [r10 - 8], rax      ; Store array[i] to array[i-1]
    mov [r10], r11          ; Store array[i-1] to array[i]

.no_swap:
    add r10, 8              ; Move to next element
    inc r9                  ; Increment inner counter
    jmp .inner_loop

.outer_loop_end:
    dec r8                  ; Decrement outer counter
    jmp .outer_loop

.sort_done:
    ; Get end time
    rdtsc
    sub rax, rbx            ; Calculate elapsed time

    pop r11
    pop r10
    pop r9
    pop r8
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to convert integer to string
; Parameter: RDI = number, RSI = buffer address
; Returns: RAX = string length
int_to_string:
    push rbx
    push rcx
    push rdx
    push rdi
    push rsi

    mov rbx, 10             ; Divisor
    mov rcx, 0              ; Digit counter
    mov r8, rsi             ; Buffer pointer

    ; Handle zero case
    cmp rdi, 0
    jne .convert
    mov byte [r8], '0'
    mov rax, 1
    jmp .done

.convert:
    ; Convert number to digits
    cmp rdi, 0
    je .format
    xor rdx, rdx
    div rbx
    add dl, '0'             ; Convert to ASCII
    push rdx                ; Push digit onto stack
    inc rcx
    jmp .convert

.format:
    ; Format digits into string
    cmp rcx, 0
    je .done
    pop rax
    mov [r8], al
    inc r8
    dec rcx
    jmp .format

.done:
    mov byte [r8], 0        ; Null terminate
    sub r8, rsi             ; Calculate length
    mov rax, r8             ; Return length

    pop rsi
    pop rdi
    pop rdx
    pop rcx
    pop rbx
    ret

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
    push rsi
    push rdx

    ; Convert number to string
    sub rsp, 32             ; Allocate buffer on stack
    mov rsi, rsp            ; Buffer address
    call int_to_string

    ; Print the number
    mov rdx, rax            ; Length
    mov rsi, rsp            ; Buffer address
    call print_string

    add rsp, 32             ; Deallocate buffer
    pop rdx
    pop rsi
    ret

_start:
    ; Print title
    mov rsi, title_msg
    mov rdx, title_len
    call print_string

    mov rsi, separator
    mov rdx, separator_len
    call print_string

    ; Test 1: Integer Addition
    mov rsi, test1_msg
    mov rdx, test1_len
    call print_string

    call benchmark_addition

    mov rsi, result_msg
    mov rdx, result_len
    call print_string

    mov rdi, rax            ; Number to print
    call print_number

    mov rsi, microseconds_msg
    mov rdx, microseconds_len
    call print_string

    ; Test 2: Memory Copy
    mov rsi, test2_msg
    mov rdx, test2_len
    call print_string

    call benchmark_memory_copy

    mov rsi, result_msg
    mov rdx, result_len
    call print_string

    mov rdi, rax            ; Number to print
    call print_number

    mov rsi, microseconds_msg
    mov rdx, microseconds_len
    call print_string

    ; Test 3: Bubble Sort
    mov rsi, test3_msg
    mov rdx, test3_len
    call print_string

    call benchmark_bubble_sort

    mov rsi, result_msg
    mov rdx, result_len
    call print_string

    mov rdi, rax            ; Number to print
    call print_number

    mov rsi, microseconds_msg
    mov rdx, microseconds_len
    call print_string

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
