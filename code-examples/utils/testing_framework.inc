; testing_framework.inc - Testing framework for assembly code ; This file
provides macros and functions for testing assembly programs section .data ; Test
framework messages test_start_msg db "Running tests...", 10, 0 test_start_len
equ $ - test_start_msg - 1 test_passed_msg db "[PASS] ", 0 test_passed_len equ $
- test_passed_msg - 1 test_failed_msg db "[FAIL] ", 0 test_failed_len equ $ -
test_failed_msg - 1 test_summary_msg db "Tests completed: ", 0 test_summary_len
equ $ - test_summary_msg - 1 passed_msg db " passed, ", 0 passed_len equ $ -
passed_msg - 1 failed_msg db " failed", 10, 0 failed_len equ $ - failed_msg - 1
newline db 10, 0 colon_space db ": ", 0 section .bss test_passed_count resq 1 ;
Count of passed tests test_failed_count resq 1 ; Count of failed tests section
.text ; Macro to initialize testing framework ; Usage: TEST_INIT %macro
TEST_INIT 0 ; Initialize counters mov qword [test_passed_count], 0 mov qword
[test_failed_count], 0 ; Print start message mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, test_start_msg ; message mov rdx, test_start_len ; message
length syscall %endmacro ; Macro to assert equality ; Usage: TEST_ASSERT_EQ
actual, expected, test_name %macro TEST_ASSERT_EQ 3 push rax push rbx push rcx
push rdx push rsi push rdi mov rax, %1 ; actual value mov rbx, %2 ; expected
value cmp rax, rbx je %%pass ; Test failed mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, test_failed_msg ; fail message mov rdx, test_failed_len ;
message length syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, %3 ;
test name mov rdx, %%test_name_len ; test name length syscall mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, newline ; newline mov rdx, 1 ; length
syscall inc qword [test_failed_count] jmp %%done %%pass: ; Test passed mov rax,
1 ; sys_write mov rdi, 1 ; stdout mov rsi, test_passed_msg ; pass message mov
rdx, test_passed_len ; message length syscall mov rax, 1 ; sys_write mov rdi, 1
; stdout mov rsi, %3 ; test name mov rdx, %%test_name_len ; test name length
syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, newline ; newline
mov rdx, 1 ; length syscall inc qword [test_passed_count] %%done: pop rdi pop
rsi pop rdx pop rcx pop rbx pop rax %%test_name_len equ $ - %3 %endmacro ; Macro
to assert that a value is zero ; Usage: TEST_ASSERT_ZERO value, test_name %macro
TEST_ASSERT_ZERO 2 push rax push rsi push rdx push rdi mov rax, %1 ; value to
test cmp rax, 0 je %%pass ; Test failed mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, test_failed_msg ; fail message mov rdx, test_failed_len ;
message length syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, %2 ;
test name mov rdx, %%test_name_len ; test name length syscall mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, newline ; newline mov rdx, 1 ; length
syscall inc qword [test_failed_count] jmp %%done %%pass: ; Test passed mov rax,
1 ; sys_write mov rdi, 1 ; stdout mov rsi, test_passed_msg ; pass message mov
rdx, test_passed_len ; message length syscall mov rax, 1 ; sys_write mov rdi, 1
; stdout mov rsi, %2 ; test name mov rdx, %%test_name_len ; test name length
syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, newline ; newline
mov rdx, 1 ; length syscall inc qword [test_passed_count] %%done: pop rdi pop
rdx pop rsi pop rax %%test_name_len equ $ - %2 %endmacro ; Macro to print test
summary ; Usage: TEST_SUMMARY %macro TEST_SUMMARY 0 push rax push rbx push rcx
push rdx push rsi push rdi ; Print summary message mov rax, 1 ; sys_write mov
rdi, 1 ; stdout mov rsi, test_summary_msg ; summary message mov rdx,
test_summary_len ; message length syscall ; Print passed count mov rdi,
[test_passed_count] call print_decimal ; Print " passed, " mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, passed_msg ; passed message mov rdx,
passed_len ; message length syscall ; Print failed count mov rdi,
[test_failed_count] call print_decimal ; Print " failed" and newline mov rax, 1
; sys_write mov rdi, 1 ; stdout mov rsi, failed_msg ; failed message mov rdx,
failed_len ; message length syscall pop rdi pop rsi pop rdx pop rcx pop rbx pop
rax %endmacro ; Function to print a decimal number ; Parameter: RDI = number to
print print_decimal: push rax push rbx push rcx push rdx push rsi push rdi mov
rax, rdi ; Number to print mov rbx, 10 ; Divisor mov rcx, 0 ; Digit counter ;
Handle zero case cmp rax, 0 jne .convert mov byte [rsp], '0' inc rcx jmp .print
.convert: ; Handle negative numbers cmp rax, 0 jge .positive neg rax push rax
mov rsi, minus_sign mov rdx, 1 mov rax, 1 ; sys_write mov rdi, 1 ; stdout
syscall pop rax .positive: ; Convert number to digits cmp rax, 0 je .print xor
rdx, rdx div rbx add dl, '0' ; Convert to ASCII push rdx ; Push digit onto stack
inc rcx jmp .positive .print: ; Print digits cmp rcx, 0 je .done pop rax mov
[rsp], al mov rsi, rsp mov rdx, 1 mov rax, 1 ; sys_write mov rdi, 1 ; stdout
syscall dec rcx jmp .print .done: pop rdi pop rsi pop rdx pop rcx pop rbx pop
rax ret section .data minus_sign db '-' section .text ; Macro to test string
equality ; Usage: TEST_ASSERT_STR_EQ str1, str2, len, test_name %macro
TEST_ASSERT_STR_EQ 4 push rax push rbx push rcx push rdx push rsi push rdi push
r8 push r9 mov rsi, %1 ; first string mov rdi, %2 ; second string mov rcx, %3 ;
length xor rax, rax ; mismatch flag .compare_loop: cmp rcx, 0 je
%%comparison_done mov bl, [rsi] mov bh, [rdi] cmp bl, bh jne %%strings_differ
inc rsi inc rdi dec rcx jmp .compare_loop %%strings_differ: mov rax, 1 ; set
mismatch flag %%comparison_done: cmp rax, 0 je %%pass ; Test failed mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, test_failed_msg ; fail message mov rdx,
test_failed_len ; message length syscall mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, %4 ; test name mov rdx, %%test_name_len ; test name length
syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, newline ; newline
mov rdx, 1 ; length syscall inc qword [test_failed_count] jmp %%done %%pass: ;
Test passed mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, test_passed_msg
; pass message mov rdx, test_passed_len ; message length syscall mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, %4 ; test name mov rdx, %%test_name_len ;
test name length syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi,
newline ; newline syscall inc qword [test_passed_count] %%done: pop r9 pop r8
pop rdi pop rsi pop rdx pop rcx pop rbx pop rax %%test_name_len equ $ - %4
%endmacro ; Macro to test memory equality ; Usage: TEST_ASSERT_MEM_EQ addr1,
addr2, len, test_name %macro TEST_ASSERT_MEM_EQ 4 push rax push rbx push rcx
push rdx push rsi push rdi push r8 push r9 mov rsi, %1 ; first memory address
mov rdi, %2 ; second memory address mov rcx, %3 ; length xor rax, rax ; mismatch
flag .compare_loop: cmp rcx, 0 je %%comparison_done mov bl, [rsi] mov bh, [rdi]
cmp bl, bh jne %%memory_differ inc rsi inc rdi dec rcx jmp .compare_loop
%%memory_differ: mov rax, 1 ; set mismatch flag %%comparison_done: cmp rax, 0 je
%%pass ; Test failed mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi,
test_failed_msg ; fail message mov rdx, test_failed_len ; message length syscall
mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, %4 ; test name mov rdx,
%%test_name_len ; test name length syscall mov rax, 1 ; sys_write mov rdi, 1 ;
stdout mov rsi, newline ; newline mov rdx, 1 ; length syscall inc qword
[test_failed_count] jmp %%done %%pass: ; Test passed mov rax, 1 ; sys_write mov
rdi, 1 ; stdout mov rsi, test_passed_msg ; pass message mov rdx, test_passed_len
; message length syscall mov rax, 1 ; sys_write mov rdi, 1 ; stdout mov rsi, %4
; test name mov rdx, %%test_name_len ; test name length syscall mov rax, 1 ;
sys_write mov rdi, 1 ; stdout mov rsi, newline ; newline mov rdx, 1 ; length
syscall inc qword [test_passed_count] %%done: pop r9 pop r8 pop rdi pop rsi pop
rdx pop rcx pop rbx pop rax %%test_name_len equ $ - %4 %endmacro
