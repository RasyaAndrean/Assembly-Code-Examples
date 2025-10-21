; complete_application.asm - Complete application demonstrating multiple concepts
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes (Linux only)

%include "utils/testing_framework.inc"
%include "utils/debug_macros.inc"

section .data
    ; Application messages
    app_title db "=== Assembly Learning Application ===", 10, 0
    app_title_len equ $ - app_title - 1

    menu_msg db 10, "Main Menu:", 10
              db "1. Calculator", 10
              db "2. String Processor", 10
              db "3. Array Operations", 10
              db "4. File Manager", 10
              db "5. Run Tests", 10
              db "6. Exit", 10
              db "Enter choice (1-6): ", 0
    menu_msg_len equ $ - menu_msg - 1

    choice_msg db "You selected option: ", 0
    choice_msg_len equ $ - choice_msg - 1

    invalid_choice_msg db "Invalid choice. Please try again.", 10, 0
    invalid_choice_len equ $ - invalid_choice_msg - 1

    goodbye_msg db "Thank you for using the Assembly Learning Application!", 10, 0
    goodbye_msg_len equ $ - goodbye_msg - 1

    newline db 10, 0

    ; Calculator messages
    calc_title db "--- Calculator ---", 10, 0
    calc_title_len equ $ - calc_title - 1
    enter_num1 db "Enter first number: ", 0
    enter_num1_len equ $ - enter_num1 - 1
    enter_num2 db "Enter second number: ", 0
    enter_num2_len equ $ - enter_num2 - 1
    result_msg db "Result: ", 0
    result_msg_len equ $ - result_msg - 1

    ; String processor messages
    str_title db "--- String Processor ---", 10, 0
    str_title_len equ $ - str_title - 1
    enter_string db "Enter a string: ", 0
    enter_string_len equ $ - enter_string - 1
    str_length_msg db "String length: ", 0
    str_length_msg_len equ $ - str_length_msg - 1
    reversed_msg db "Reversed string: ", 0
    reversed_msg_len equ $ - reversed_msg - 1

    ; Array operations messages
    array_title db "--- Array Operations ---", 10, 0
    array_title_len equ $ - array_title - 1
    array_size_msg db "Enter array size (max 10): ", 0
    array_size_msg_len equ $ - array_size_msg - 1
    enter_element db "Enter element: ", 0
    enter_element_len equ $ - enter_element - 1
    array_sum_msg db "Array sum: ", 0
    array_sum_msg_len equ $ - array_sum_msg - 1
    array_avg_msg db "Array average: ", 0
    array_avg_msg_len equ $ - array_avg_msg - 1

    ; File manager messages
    file_title db "--- File Manager ---", 10, 0
    file_title_len equ $ - file_title - 1
    enter_filename db "Enter filename: ", 0
    enter_filename_len equ $ - enter_filename - 1
    file_created_msg db "File created successfully!", 10, 0
    file_created_msg_len equ $ - file_created_msg - 1
    file_error_msg db "Error creating file!", 10, 0
    file_error_msg_len equ $ - file_error_msg - 1

    ; Test messages
    test_title db "--- Running Tests ---", 10, 0
    test_title_len equ $ - test_title - 1

    ; Buffers
    input_buffer times 256 db 0
    string_buffer times 256 db 0
    filename_buffer times 256 db 0
    array_buffer times 80 db 0    ; Space for 10 qwords

    ; Test data
    test_string1 db "Hello", 0
    test_string2 db "Hello", 0
    test_array dq 1, 2, 3, 4, 5

section .bss
    choice resb 1
    num1 resq 1
    num2 resq 1
    result resq 1
    array_size resq 1
    array_sum resq 1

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

; Function to read input
; Parameters: RDI = buffer address, RSI = max length
; Returns: RAX = number of bytes read
read_input:
    push rbx
    push rcx
    push rdx
    push rdi
    push rsi

    mov rax, 0              ; sys_read
    mov rbx, rdi            ; buffer
    mov rcx, rsi            ; max length
    mov rdi, 0              ; stdin
    mov rsi, rbx            ; buffer
    mov rdx, rcx            ; max length
    syscall

    pop rsi
    pop rdi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to convert string to integer
; Parameters: RDI = string address
; Returns: RAX = integer value
string_to_int:
    push rbx
    push rcx
    push rdx
    push rsi

    mov rbx, rdi            ; string address
    xor rax, rax            ; result
    mov rcx, 10             ; base

.convert_loop:
    movzx rsi, byte [rbx]   ; load character
    cmp rsi, 0              ; check for null terminator
    je .conversion_done
    cmp rsi, '0'            ; check if digit
    jl .conversion_done
    cmp rsi, '9'
    jg .conversion_done

    sub rsi, '0'            ; convert to digit
    mul rcx                 ; multiply result by 10
    add rax, rsi            ; add digit
    inc rbx                 ; next character
    jmp .convert_loop

.conversion_done:
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to convert integer to string
; Parameters: RDI = integer, RSI = buffer address
; Returns: RDX = string length
int_to_string:
    push rbx
    push rcx
    push r8
    push r9
    push r10

    mov rbx, rdi            ; integer
    mov r8, rsi             ; buffer
    mov rcx, 0              ; digit count
    mov r9, 10              ; base

    ; Handle zero case
    cmp rbx, 0
    jne .convert
    mov byte [r8], '0'
    mov rdx, 1
    jmp .done

.convert:
    ; Handle negative numbers
    cmp rbx, 0
    jge .positive
    neg rbx
    mov byte [r8], '-'
    inc r8
    inc rcx

.positive:
    ; Convert to digits
    cmp rbx, 0
    je .format
    xor rdx, rdx
    div r9
    add dl, '0'             ; convert to ASCII
    push rdx                ; push digit
    inc rcx
    jmp .positive

.format:
    ; Format digits
    cmp rcx, 0
    je .done
    pop rax
    mov [r8], al
    inc r8
    dec rcx
    jmp .format

.done:
    mov byte [r8], 0        ; null terminate
    sub r8, rsi             ; calculate length
    mov rdx, r8             ; return length

    pop r10
    pop r9
    pop r8
    pop rcx
    pop rbx
    ret

; Calculator function
calculator:
    ; Print title
    mov rsi, calc_title
    mov rdx, calc_title_len
    call print_string

    ; Get first number
    mov rsi, enter_num1
    mov rdx, enter_num1_len
    call print_string

    mov rdi, input_buffer
    mov rsi, 255
    call read_input

    mov rdi, input_buffer
    call string_to_int
    mov [num1], rax

    ; Get second number
    mov rsi, enter_num2
    mov rdx, enter_num2_len
    call print_string

    mov rdi, input_buffer
    mov rsi, 255
    call read_input

    mov rdi, input_buffer
    call string_to_int
    mov [num2], rax

    ; Perform addition
    mov rax, [num1]
    add rax, [num2]
    mov [result], rax

    ; Print result
    mov rsi, result_msg
    mov rdx, result_msg_len
    call print_string

    mov rdi, [result]
    mov rsi, input_buffer
    call int_to_string

    mov rsi, input_buffer
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    ret

; String length function
; Parameters: RDI = string address
; Returns: RAX = string length
string_length:
    push rbx
    xor rax, rax            ; counter
    mov rbx, rdi            ; string address

.length_loop:
    cmp byte [rbx + rax], 0 ; check for null terminator
    je .length_done
    inc rax                 ; increment counter
    jmp .length_loop

.length_done:
    pop rbx
    ret

; String reverse function
; Parameters: RDI = source string, RSI = destination buffer
string_reverse:
    push rbx
    push rcx
    push rdx
    push r8
    push r9

    mov rbx, rdi            ; source string
    mov r8, rsi             ; destination buffer

    ; Get string length
    call string_length
    mov rcx, rax            ; length
    mov r9, rcx             ; save length

    ; Reverse copy
    xor rdx, rdx            ; index

.reverse_loop:
    cmp rdx, rcx
    jge .reverse_done
    mov al, [rbx + rdx]     ; load character
    mov [r8 + rcx - rdx - 1], al ; store in reverse position
    inc rdx
    jmp .reverse_loop

.reverse_done:
    mov byte [r8 + r9], 0   ; null terminate

    pop r9
    pop r8
    pop rdx
    pop rcx
    pop rbx
    ret

; String processor function
string_processor:
    ; Print title
    mov rsi, str_title
    mov rdx, str_title_len
    call print_string

    ; Get string
    mov rsi, enter_string
    mov rdx, enter_string_len
    call print_string

    mov rdi, input_buffer
    mov rsi, 255
    call read_input

    ; Remove newline if present
    mov rbx, input_buffer
    xor rcx, rcx

.remove_newline:
    cmp byte [rbx + rcx], 0
    je .newline_removed
    cmp byte [rbx + rcx], 10
    jne .not_newline
    mov byte [rbx + rcx], 0
    jmp .newline_removed
.not_newline:
    inc rcx
    jmp .remove_newline

.newline_removed:
    ; Get string length
    mov rdi, input_buffer
    call string_length
    mov [result], rax

    ; Print length
    mov rsi, str_length_msg
    mov rdx, str_length_msg_len
    call print_string

    mov rdi, [result]
    mov rsi, input_buffer
    call int_to_string

    mov rsi, input_buffer
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Reverse string
    mov rsi, reversed_msg
    mov rdx, reversed_msg_len
    call print_string

    mov rdi, input_buffer
    mov rsi, string_buffer
    call string_reverse

    mov rsi, string_buffer
    mov rdx, [result]
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    ret

; Array sum function
; Parameters: RDI = array address, RSI = array size
; Returns: RAX = sum
array_sum_func:
    push rbx
    push rcx
    push rdx

    mov rbx, rdi            ; array address
    mov rcx, rsi            ; array size
    xor rax, rax            ; sum
    xor rdx, rdx            ; index

.sum_loop:
    cmp rdx, rcx
    jge .sum_done
    mov r8, [rbx + rdx * 8] ; load element
    add rax, r8             ; add to sum
    inc rdx
    jmp .sum_loop

.sum_done:
    pop rdx
    pop rcx
    pop rbx
    ret

; Array operations function
array_operations:
    ; Print title
    mov rsi, array_title
    mov rdx, array_title_len
    call print_string

    ; Get array size
    mov rsi, array_size_msg
    mov rdx, array_size_msg_len
    call print_string

    mov rdi, input_buffer
    mov rsi, 255
    call read_input

    mov rdi, input_buffer
    call string_to_int
    mov [array_size], rax

    ; Validate array size
    cmp rax, 0
    jl .invalid_size
    cmp rax, 10
    jg .invalid_size

    ; Get array elements
    mov rcx, 0              ; index

.get_elements:
    cmp rcx, [array_size]
    jge .elements_done

    ; Prompt for element
    mov rsi, enter_element
    mov rdx, enter_element_len
    call print_string

    mov rdi, input_buffer
    mov rsi, 255
    call read_input

    mov rdi, input_buffer
    call string_to_int
    mov [array_buffer + rcx * 8], rax

    inc rcx
    jmp .get_elements

.elements_done:
    ; Calculate sum
    mov rdi, array_buffer
    mov rsi, [array_size]
    call array_sum_func
    mov [array_sum], rax

    ; Print sum
    mov rsi, array_sum_msg
    mov rdx, array_sum_msg_len
    call print_string

    mov rdi, [array_sum]
    mov rsi, input_buffer
    call int_to_string

    mov rsi, input_buffer
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Calculate average
    mov rsi, array_avg_msg
    mov rdx, array_avg_msg_len
    call print_string

    mov rax, [array_sum]
    mov rbx, [array_size]
    xor rdx, rdx
    div rbx                 ; rax = sum / size

    mov rdi, rax
    mov rsi, input_buffer
    call int_to_string

    mov rsi, input_buffer
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    jmp .array_done

.invalid_size:
    mov rsi, invalid_choice_msg
    mov rdx, invalid_choice_len
    call print_string

.array_done:
    ret

; File manager function
file_manager:
    ; Print title
    mov rsi, file_title
    mov rdx, file_title_len
    call print_string

    ; Get filename
    mov rsi, enter_filename
    mov rdx, enter_filename_len
    call print_string

    mov rdi, filename_buffer
    mov rsi, 255
    call read_input

    ; Remove newline if present
    mov rbx, filename_buffer
    xor rcx, rcx

.remove_newline:
    cmp byte [rbx + rcx], 0
    je .newline_removed
    cmp byte [rbx + rcx], 10
    jne .not_newline
    mov byte [rbx + rcx], 0
    jmp .newline_removed
.not_newline:
    inc rcx
    jmp .remove_newline

.newline_removed:
    ; Create file
    mov rax, 2              ; sys_open
    mov rdi, filename_buffer ; filename
    mov rsi, 0q101o         ; O_WRONLY | O_CREAT | O_TRUNC
    mov rdx, 0o644          ; File permissions
    syscall

    cmp rax, 0
    jl .file_error

    ; Close file
    mov rbx, rax            ; file descriptor
    mov rax, 3              ; sys_close
    mov rdi, rbx            ; file descriptor
    syscall

    ; Print success message
    mov rsi, file_created_msg
    mov rdx, file_created_msg_len
    call print_string
    jmp .file_done

.file_error:
    mov rsi, file_error_msg
    mov rdx, file_error_msg_len
    call print_string

.file_done:
    ret

; Test functions
run_tests:
    ; Print title
    mov rsi, test_title
    mov rdx, test_title_len
    call print_string

    ; Initialize testing framework
    TEST_INIT

    ; Test 1: String length
    mov rdi, test_string1
    call string_length
    TEST_ASSERT_EQ rax, 5, "string_length('Hello') = 5"

    ; Test 2: String equality
    TEST_ASSERT_STR_EQ test_string1, test_string2, 5, "string equality test"

    ; Test 3: Array sum
    mov rdi, test_array
    mov rsi, 5
    call array_sum_func
    TEST_ASSERT_EQ rax, 15, "array_sum([1,2,3,4,5]) = 15"

    ; Print test summary
    TEST_SUMMARY

    ret

; Main menu function
main_menu:
    ; Print application title
    mov rsi, app_title
    mov rdx, app_title_len
    call print_string

.menu_loop:
    ; Print menu
    mov rsi, menu_msg
    mov rdx, menu_msg_len
    call print_string

    ; Read choice
    mov rdi, choice
    mov rsi, 1
    call read_input

    ; Process choice
    mov al, [choice]
    cmp al, '1'
    je .calculator_option
    cmp al, '2'
    je .string_option
    cmp al, '3'
    je .array_option
    cmp al, '4'
    je .file_option
    cmp al, '5'
    je .test_option
    cmp al, '6'
    je .exit_option

    ; Invalid choice
    mov rsi, invalid_choice_msg
    mov rdx, invalid_choice_len
    call print_string
    jmp .menu_loop

.calculator_option:
    call calculator
    jmp .menu_loop

.string_option:
    call string_processor
    jmp .menu_loop

.array_option:
    call array_operations
    jmp .menu_loop

.file_option:
    call file_manager
    jmp .menu_loop

.test_option:
    call run_tests
    jmp .menu_loop

.exit_option:
    mov rsi, goodbye_msg
    mov rdx, goodbye_msg_len
    call print_string
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall

_start:
    ; Initialize data
    mov qword [num1], 0
    mov qword [num2], 0
    mov qword [result], 0
    mov qword [array_size], 0
    mov qword [array_sum], 0

    ; Run main menu
    call main_menu
