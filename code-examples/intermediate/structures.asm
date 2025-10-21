; structures.asm - Working with structures in assembly
; Difficulty: Intermediate
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes

section .data
    ; Define a student structure
    ; Structure layout:
    ; Offset 0: name (32 bytes)
    ; Offset 32: age (8 bytes)
    ; Offset 40: grade (8 bytes)
    ; Total size: 48 bytes

    student1:
        .name db "John Doe           "  ; 32 bytes for name
        .age dq 20                      ; 8 bytes for age
        .grade dq 85.5                  ; 8 bytes for grade

    student2:
        .name db "Jane Smith         "  ; 32 bytes for name
        .age dq 19                      ; 8 bytes for age
        .grade dq 92.0                  ; 8 bytes for grade

    result dq 0                         ; Storage for calculations
    newline db 10, 0                    ; Newline character

section .bss
    ; Uninitialized data section
    temp_student: resb 48               ; Reserve space for a student structure

section .text
    global _start

; Function to calculate average grade of two students
; Parameters: RDI = address of first student, RSI = address of second student
; Returns: XMM0 = average grade
calculate_average_grade:
    push rbp
    mov rbp, rsp

    ; Load grades from both students
    movsd xmm0, [rdi + 40]  ; Load grade from first student (offset 40)
    movsd xmm1, [rsi + 40]  ; Load grade from second student (offset 40)

    ; Add grades
    addsd xmm0, xmm1        ; XMM0 = grade1 + grade2

    ; Divide by 2 to get average
    movsd xmm1, [divisor]   ; Load divisor (2.0)
    divsd xmm0, xmm1        ; XMM0 = (grade1 + grade2) / 2

    pop rbp
    ret

; Function to get older student
; Parameters: RDI = address of first student, RSI = address of second student
; Returns: RAX = address of older student
get_older_student:
    push rbp
    mov rbp, rsp

    mov rax, rdi            ; Assume first student is older
    mov rbx, [rdi + 32]     ; Load age of first student (offset 32)
    mov rcx, [rsi + 32]     ; Load age of second student (offset 32)

    cmp rbx, rcx            ; Compare ages
    jge .done               ; If first >= second, return first
    mov rax, rsi            ; Otherwise, return second

.done:
    pop rbp
    ret

section .data
    divisor dq 2.0          ; Divisor for average calculation

section .text
_start:
    ; Calculate average grade
    mov rdi, student1       ; Address of first student
    mov rsi, student2       ; Address of second student
    call calculate_average_grade
    ; Result is in XMM0

    ; Store result
    movsd [result], xmm0

    ; Find older student
    mov rdi, student1       ; Address of first student
    mov rsi, student2       ; Address of second student
    call get_older_student
    ; Result (address) is in RAX

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
