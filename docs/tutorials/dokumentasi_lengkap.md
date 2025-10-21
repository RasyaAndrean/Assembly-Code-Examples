# Dokumentasi Coding Assembly - Panduan Lengkap

## Cover Page & Metadata

- **Judul**: Dokumentasi Coding Assembly - Panduan Lengkap
- **Versi**: 1.0
- **Tanggal Pembuatan**: 2025-10-20
- **Target Audience**: Developer, Computer Science Students, System Programmers
- **Prerequisites**: Basic understanding of computer architecture and programming concepts
- **Estimasi Waktu Belajar**: 1 minggu (dengan latihan praktis)

## Table of Contents

1. [Pengenalan Assembly](#1-pengenalan-assembly)
   1.1. [Mengapa Assembly?](#11-mengapa-assembly)
   1.2. [Assembly vs High-Level Languages](#12-assembly-vs-high-level-languages)
2. [Arsitektur Processor](#2-arsitektur-processor)
   2.1. [x86-64 (64-bit Intel/AMD)](#21-x86-64-64-bit-intelamd)
   2.2. [ARM64 (64-bit ARM)](#22-arm64-64-bit-arm)
3. [Syntax Assembly](#3-syntax-assembly)
   3.1. [Format Intel x86-64](#31-format-intel-x86-64)
   3.2. [Format AT&T (GNU Assembly)](#32-format-att-gnu-assembly)
   3.3. [Format ARM64](#33-format-arm64)
4. [Instruksi Dasar x86-64](#4-instruksi-dasar-x86-64)
   4.1. [Data Movement](#41-data-movement)
   4.2. [Arithmetic](#42-arithmetic)
   4.3. [Logical Operations](#43-logical-operations)
   4.4. [Comparison & Flags](#44-comparison--flags)
   4.5. [Control Flow (Jumps)](#45-control-flow-jumps)
   4.6. [Function Calls](#46-function-calls)
5. [Program Structure](#5-program-structure)
   5.1. [Minimal Program (x86-64 Linux)](#51-minimal-program-x86-64-linux)
   5.2. [Sections](#52-sections)
   5.3. [Function Definition](#53-function-definition)
6. [Memory Management](#6-memory-management)
   6.1. [Memory Addressing Modes](#61-memory-addressing-modes)
   6.2. [Stack Operations](#62-stack-operations)
   6.3. [Data Types](#63-data-types)
7. [Common Patterns](#7-common-patterns)
   7.1. [Loop](#71-loop)
   7.2. [Conditional](#72-conditional)
   7.3. [String Operations](#73-string-operations)
   7.4. [Function Call](#74-function-call)
8. [Debugging & Development](#8-debugging--development)
   8.1. [Assembly Tools](#81-assembly-tools)
   8.2. [GDB Commands](#82-gdb-commands)
9. [Optimization Techniques](#9-optimization-techniques)
   9.1. [Register Usage](#91-register-usage)
   9.2. [Pipeline Optimization](#92-pipeline-optimization)
   9.3. [Branch Prediction](#93-branch-prediction)
10. [Platform-Specific](#10-platform-specific)
    10.1. [Linux Syscalls](#101-linux-syscalls)
    10.2. [Windows x64](#102-windows-x64)
11. [Checklist for Assembly Development](#11-checklist-for-assembly-development)
12. [Best Practices](#12-best-practices)
13. [Testing & Validation](#13-testing--validation)
14. [Troubleshooting & FAQ](#14-troubleshooting--faq)
15. [Appendix](#15-appendix)
    15.1. [Glossary](#151-glossary)
    15.2. [Quick Reference](#152-quick-reference)
    15.3. [Resources](#153-resources)

## 1. Pengenalan Assembly

Assembly adalah bahasa pemrograman tingkat rendah yang merepresentasikan instruksi mesin secara langsung. Setiap perintah assembly diterjemahkan ke dalam bytecode mesin (machine code) yang dapat dieksekusi oleh CPU.

### 1.1 Mengapa Assembly?

- **Kontrol penuh** atas hardware
- **Performance optimal** untuk operasi kritis
- **Direct memory management**
- **Debugging system-level** masalah
- **Embedded systems** development

### 1.2 Assembly vs High-Level Languages

```
High-Level (Python/C): x = a + b
    ↓
Assembly:
    MOV EAX, [a]      ; Load nilai a ke register EAX
    ADD EAX, [b]      ; Add nilai b ke EAX
    MOV [x], EAX      ; Store hasil ke x
    ↓
Machine Code: 8B45F8 03459C 8945FC ...
```

## 2. Arsitektur Processor

### 2.1 x86-64 (64-bit Intel/AMD)

#### Registers (64-bit)

```
General Purpose:
  RAX - Accumulator (arithmetic, return values)
  RBX - Base (general purpose)
  RCX - Counter (loop counter)
  RDX - Data (arithmetic, I/O)
  RSI - Source Index (string operations)
  RDI - Destination Index (string operations)
  RBP - Base Pointer (stack frame)
  RSP - Stack Pointer (stack top)
  R8-R15 - Additional general purpose

Special Purpose:
  RIP - Instruction Pointer (program counter)
  RFLAGS - Flags register (status)

Floating Point:
  XMM0-XMM15 - SSE registers (128-bit)
  YMM0-YMM15 - AVX registers (256-bit)
  ZMM0-ZMM31 - AVX-512 registers (512-bit)
```

#### Register Naming Convention

```
64-bit: R[A-D]X, R[B-D]P, R[S-D]I, R[8-15]
32-bit: E[A-D]X, E[B-D]P, E[S-D]I, R[8-15]D
16-bit: [A-D]X, [B-D]P, [S-D]I
8-bit:  [A-D]L, [A-D]H
```

#### Register Sizes

```
RAX (64-bit) = 1000 0000 0000 0000 (full 64-bit)
EAX (32-bit) = 1000 0000 0000 0000 (lower 32-bit, upper 32 zeroed)
AX  (16-bit) = 1000 0000 (lower 16-bit)
AL  (8-bit)  = 0000 0000 (lower 8-bit)
AH  (8-bit)  = 0000 0000 (high 8-bit of AX)
```

### 2.2 ARM64 (64-bit ARM)

#### Registers

```
General Purpose:
  X0-X30 - 64-bit registers
  W0-W30 - 32-bit registers (lower half of X0-X30)

Special Purpose:
  X31/SP - Stack Pointer
  X30/LR - Link Register (return address)
  PC - Program Counter

Floating Point:
  V0-V31 - NEON/FP registers (128-bit)
  D0-D31 - Double precision (lower 64-bit)
  S0-S31 - Single precision (lower 32-bit)
```

## 3. Syntax Assembly

### 3.1 Format Intel x86-64

```
LABEL:    ; Label definition
    MNEMONIC DEST, SRC        ; Instruction
    ; Comment

Example:
main:
    MOV RAX, RBX              ; Move RBX ke RAX
    ADD RAX, 10               ; Add 10 ke RAX
    RET                       ; Return
```

### 3.2 Format AT&T (GNU Assembly)

```
.global main
main:
    movq %rbx, %rax           ; Move RBX ke RAX
    addq $10, %rax            ; Add 10 ke RAX
    ret
```

### 3.3 Format ARM64

```
.global main
main:
    MOV X0, X1                ; Move X1 ke X0
    ADD X0, X0, #10           ; Add 10 ke X0
    RET                       ; Return
```

## 4. Instruksi Dasar x86-64

### 4.1 Data Movement

```
MOV dest, src         ; Move (Copy)
MOVABS dest, src      ; Move 64-bit immediate
MOVZX dest, src       ; Move with zero extend
MOVSX dest, src       ; Move with sign extend
LEA dest, [src]       ; Load effective address

Examples:
MOV RAX, RBX          ; RAX = RBX
MOV RAX, 0x1000       ; RAX = 4096
MOV [RAX], RBX        ; Memory[RAX] = RBX
MOV RCX, [RAX]        ; RCX = Memory[RAX]
MOVZX RAX, AL         ; RAX = AL (zero extended)
```

### 4.2 Arithmetic

```
ADD dest, src         ; dest += src
SUB dest, src         ; dest -= src
MUL src               ; RAX = RAX * src (64-bit result in RDX:RAX)
IMUL dest, src        ; dest *= src (signed)
DIV src               ; RAX = RDX:RAX / src, RDX = remainder
IDIV src              ; Signed divide
INC dest              ; dest++
DEC dest              ; dest--
NEG dest              ; dest = -dest

Examples:
ADD RAX, RBX          ; RAX += RBX
SUB RAX, 5            ; RAX -= 5
MUL RBX               ; RDX:RAX = RAX * RBX
DIV RCX               ; RAX = RDX:RAX / RCX
```

### 4.3 Logical Operations

```
AND dest, src         ; dest &= src (bitwise AND)
OR dest, src          ; dest |= src (bitwise OR)
XOR dest, src         ; dest ^= src (bitwise XOR)
NOT dest              ; dest = ~dest (bitwise NOT)
SHL dest, count       ; dest <<= count (shift left)
SHR dest, count       ; dest >>= count (logical shift right)
SAR dest, count       ; dest >>= count (arithmetic shift right)
ROL dest, count       ; dest rotate left
ROR dest, count       ; dest rotate right

Examples:
AND RAX, 0xFF         ; RAX &= 255 (mask lower byte)
XOR RAX, RAX          ; RAX = 0 (fast zero)
SHL RAX, 3            ; RAX <<= 3 (multiply by 8)
```

### 4.4 Comparison & Flags

```
CMP dest, src         ; Compare (set flags, no result)
TEST dest, src        ; AND (set flags, no result)

Flags Register (RFLAGS):
  ZF (Zero Flag)      - Set if result is zero
  CF (Carry Flag)     - Set if unsigned overflow
  SF (Sign Flag)      - Set if result is negative
  OF (Overflow Flag)  - Set if signed overflow

Examples:
CMP RAX, RBX          ; Compare RAX and RBX
TEST RAX, RAX         ; Test if RAX is zero
```

### 4.5 Control Flow (Jumps)

```
JMP label             ; Unconditional jump
JZ label              ; Jump if zero (ZF=1)
JNZ label             ; Jump if not zero (ZF=0)
JE label              ; Jump if equal
JNE label             ; Jump if not equal
JL label              ; Jump if less (SF != OF)
JLE label             ; Jump if less or equal
JG label              ; Jump if greater
JGE label             ; Jump if greater or equal
JB label              ; Jump if below (unsigned, CF=1)
JBE label             ; Jump if below or equal
JA label              ; Jump if above (unsigned, CF=0 & ZF=0)
JAE label             ; Jump if above or equal
JC label              ; Jump if carry
JNC label             ; Jump if no carry
JS label              ; Jump if sign
JNS label             ; Jump if no sign
JO label              ; Jump if overflow
JNO label             ; Jump if no overflow

Examples:
CMP RAX, 0
JZ .zero              ; Jump jika RAX = 0
CMP RAX, RBX
JL .less              ; Jump jika RAX < RBX
```

### 4.6 Function Calls

```
CALL label            ; Call function (push RIP, jump)
RET                   ; Return (pop RIP)
PUSH src              ; Push ke stack (RSP -= 8)
POP dest              ; Pop dari stack (RSP += 8)

Calling Convention (System V AMD64 ABI - Linux):
  Arguments: RDI, RSI, RDX, RCX, R8, R9
  Return value: RAX (64-bit), RDX:RAX (128-bit)
  Callee-saved: RBX, RSP, RBP, R12-R15
  Caller-saved: RAX, RCX, RDX, RSI, RDI, R8-R11

Calling Convention (Microsoft x64 - Windows):
  Arguments: RCX, RDX, R8, R9
  Return value: RAX
  Caller-saved: RAX, RCX, RDX, R8-R11
```

## 5. Program Structure

### 5.1 Minimal Program (x86-64 Linux)

```nasm
; hello.asm - Minimal assembly program

section .data
    msg db "Hello, Assembly!", 0
    len equ $ - msg

section .text
    global _start

_start:
    ; Write syscall (SYS_write = 1)
    mov rax, 1              ; syscall number (write)
    mov rdi, 1              ; file descriptor (stdout = 1)
    lea rsi, [rel msg]      ; buffer address
    mov rdx, len            ; buffer length
    syscall

    ; Exit syscall (SYS_exit = 60)
    mov rax, 60             ; syscall number (exit)
    mov rdi, 0              ; exit code
    syscall
```

### 5.2 Sections

```
section .text           ; Executable code
section .data           ; Initialized data
section .rodata         ; Read-only data
section .bss            ; Uninitialized data
section .const          ; Constants
```

### 5.3 Function Definition

```nasm
section .text
    global add_numbers

; Function: add_numbers(int a, int b) -> int
; Parameters: rdi=a, rsi=b
; Return: rax=result
add_numbers:
    push rbp                ; Save old base pointer
    mov rbp, rsp            ; Setup new base pointer

    mov rax, rdi            ; RAX = a
    add rax, rsi            ; RAX += b

    pop rbp                 ; Restore base pointer
    ret                     ; Return
```

## 6. Memory Management

### 6.1 Memory Addressing Modes

```
Direct Addressing:
    MOV RAX, 0x1000         ; Direct value

Register Addressing:
    MOV RAX, RBX            ; Register value

Indirect Addressing:
    MOV RAX, [RBX]          ; Memory at RBX
    MOV RAX, [RBX + 8]      ; Memory at RBX + 8
    MOV RAX, [RBX + RCX*2]  ; Memory at RBX + (RCX * 2)
    MOV RAX, [RBX + RCX*4 + 16]  ; Complex addressing

RIP-Relative (Position Independent):
    lea rax, [rel label]    ; Address of label
    mov rax, [rel data]     ; Data relative to RIP
```

### 6.2 Stack Operations

```
Stack Layout (grows downward on x86-64):
    [Argument N]
    ...
    [Argument 2]
    [Argument 1]
    [Return Address]  ← RSP after CALL
    [Saved RBP]       ← RSP after PUSH RBP
    [Local variables] ← RSP after SUB RSP, size

Example Stack Frame:
push rbp                ; Save caller's base pointer
mov rbp, rsp            ; Setup new base pointer
sub rsp, 32             ; Allocate 32 bytes for locals
                        ; Use [rbp-8], [rbp-16], etc.
add rsp, 32             ; Deallocate locals
pop rbp                 ; Restore base pointer
ret
```

### 6.3 Data Types

```
byte      - 8 bits
word      - 16 bits
dword     - 32 bits
qword     - 64 bits
float     - 32-bit IEEE 754
double    - 64-bit IEEE 754

Definition:
    db 0x42             ; byte
    dw 0x1234           ; word
    dd 0x12345678       ; dword
    dq 0x123456789ABC   ; qword

Arrays:
    array: dd 1, 2, 3, 4, 5    ; 5 dwords
    zeros: dd 0 times 10       ; 10 zeros
```

## 7. Common Patterns

### 7.1 Loop

```nasm
; Loop 10 times
mov rcx, 10             ; Counter = 10
.loop:
    ; Do work here
    dec rcx              ; rcx--
    jnz .loop            ; Jump if not zero
```

### 7.2 Conditional

```nasm
; if (RAX == RBX)
cmp rax, rbx
je .equal
    ; Not equal code
    jmp .done
.equal:
    ; Equal code
.done:
```

### 7.3 String Operations

```nasm
; Copy string
lea rsi, [rel src]      ; Source address
lea rdi, [rel dst]      ; Destination address
mov rcx, 10             ; Length
.copy_loop:
    mov al, [rsi]       ; Load byte
    mov [rdi], al       ; Store byte
    inc rsi
    inc rdi
    dec rcx
    jnz .copy_loop
```

### 7.4 Function Call

```nasm
; Prepare arguments and call
mov rdi, 10             ; arg1
mov rsi, 20             ; arg2
mov rdx, 30             ; arg3
call some_function
; rax contains return value
```

## 8. Debugging & Development

### 8.1 Assembly Tools

```
Assembler:
  nasm file.asm -o file.o        ; NASM assembler
  as file.s -o file.o            ; GNU as (AT&T syntax)

Linker:
  ld file.o -o executable        ; Link object file

Debugger:
  gdb ./executable                ; GNU Debugger
  lldb ./executable               ; LLVM Debugger

Disassembler:
  objdump -d file.o               ; Disassemble
  ndisasm file.bin                ; NASM disassembler
```

### 8.2 GDB Commands

```
gdb ./program
(gdb) break main                ; Set breakpoint
(gdb) run                       ; Run program
(gdb) stepi                     ; Step instruction
(gdb) nexti                     ; Next instruction
(gdb) registers                 ; Show all registers
(gdb) print $rax                ; Print register value
(gdb) x/10x $sp                 ; Examine memory (hex)
(gdb) disassemble main          ; Disassemble function
(gdb) info breakpoints          ; List breakpoints
```

## 9. Optimization Techniques

### 9.1 Register Usage

```
; Bad: Multiple memory accesses
mov rax, [addr]
add rax, [addr2]
mov [addr3], rax

; Good: Use registers
mov rax, [addr]
mov rbx, [addr2]
add rax, rbx
mov [addr3], rax
```

### 9.2 Pipeline Optimization

```
; Avoid data dependencies
mov rax, [rbx]
mov rcx, rax            ; Dependent: Wait for RAX
add rcx, 1

; Better: Parallelize
mov rax, [rbx]
mov rcx, [rdx]          ; Independent: Can execute in parallel
add rax, 1
add rcx, 1
```

### 9.3 Branch Prediction

```
; Likely branch first
cmp rax, 0
je .rare_case
    ; Common path (no jump)
    ...
    jmp .done
.rare_case:
    ; Rare path
    ...
.done:
```

## 10. Platform-Specific

### 10.1 Linux Syscalls

```
rax: syscall number
rdi, rsi, rdx, r10, r8, r9: arguments

Common syscalls:
  0 - read
  1 - write
  2 - open
  3 - close
  60 - exit

Example: write to stdout
mov rax, 1              ; sys_write
mov rdi, 1              ; fd = stdout
lea rsi, [rel msg]      ; buffer
mov rdx, len            ; length
syscall
```

### 10.2 Windows x64

```
rcx, rdx, r8, r9: arguments
rax: return value

Stack alignment: 16 bytes before CALL
Shadow space: 32 bytes on stack for arguments
```

## 11. Checklist for Assembly Development

- [ ] Understand target architecture (x86-64/ARM64)
- [ ] Know calling conventions
- [ ] Plan register usage
- [ ] Implement stack frame correctly
- [ ] Handle all edge cases
- [ ] Test with GDB/LLDB
- [ ] Verify memory access safety
- [ ] Profile for performance
- [ ] Document code clearly
- [ ] Add debug symbols (-g flag)

## 12. Best Practices

### 12.1 Code Organization

- Use meaningful label names
- Comment your code extensively
- Follow consistent indentation
- Separate data and code sections
- Use constants instead of magic numbers

### 12.2 Performance Tips

- Minimize memory accesses
- Use registers effectively
- Avoid unnecessary jumps
- Consider instruction pairing
- Profile your code

### 12.3 Security Considerations

- Validate all inputs
- Prevent buffer overflows
- Be careful with pointer arithmetic
- Sanitize user data
- Use stack canaries when possible

## 13. Testing & Validation

### 13.1 Unit Testing Approach

Assembly code can be tested by:

1. Writing test functions that call your assembly routines
2. Using assertions to verify results
3. Testing edge cases
4. Using debuggers to step through code

### 13.2 Debugging Techniques

- Use GDB/LLDB for step-by-step execution
- Set breakpoints at critical sections
- Examine register values
- Check memory contents
- Use disassemblers to verify generated code

## 14. Troubleshooting & FAQ

### 14.1 Common Issues

**Problem**: Segmentation fault when running assembly program
**Symptoms**: Program crashes immediately or at specific points
**Root Cause**: Invalid memory access, stack corruption, or incorrect syscalls
**Solution**: Check memory addresses, verify stack operations, validate syscall parameters
**Prevention**: Use debuggers, validate pointers, check array bounds

**Problem**: Incorrect results from arithmetic operations
**Symptoms**: Calculations produce unexpected values
**Root Cause**: Overflow, incorrect register usage, or misunderstanding of signed/unsigned operations
**Solution**: Check flags register, verify operand sizes, use appropriate instructions
**Prevention**: Understand data types, check for overflow conditions

### 14.2 Frequently Asked Questions

**Q**: Why should I learn assembly language in the modern era?
**A**: Assembly language provides deep understanding of how computers work, enables optimization of critical code sections, and is essential for system-level programming, embedded systems, and reverse engineering.

**Q**: Which assembler should I use?
**A**: For x86-64, NASM is popular on Linux, while MASM is common on Windows. For cross-platform development, GNU AS (part of GCC) is widely available.

**Q**: How do I debug assembly code?
**A**: Use GDB on Linux or Visual Studio Debugger on Windows. These tools allow you to step through instructions, examine registers, and inspect memory.

## 15. Appendix

### 15.1 Glossary

- **Assembly Language**: A low-level programming language that represents machine code instructions in a human-readable form.
- **Machine Code**: The binary representation of instructions that a CPU can execute directly.
- **Register**: A small, fast storage location within the CPU used to hold data and addresses.
- **Syscall**: A system call, which is a request made by a program to the operating system for a service.
- **Stack Frame**: A data structure that contains the parameters, return address, and local variables for a function call.

### 15.2 Quick Reference

#### x86-64 Register Usage

- RAX: Accumulator, return values
- RBX: Base register
- RCX: Counter register
- RDX: Data register
- RSI: Source index
- RDI: Destination index
- RBP: Base pointer
- RSP: Stack pointer

#### Common Instructions

- MOV: Move data
- ADD/SUB: Arithmetic operations
- CMP: Compare values
- JMP/JE/JNE: Jump instructions
- CALL/RET: Function calls
- PUSH/POP: Stack operations

### 15.3 Resources

- [Intel Software Developer Manuals](https://software.intel.com/content/www/us/en/develop/articles/intel-sdm.html)
- [AMD Architecture Programmer's Manual](https://developer.amd.com/resources/developer-guides-manuals/)
- [NASM Documentation](https://www.nasm.us/doc/)
- [GNU Assembler Manual](https://sourceware.org/binutils/docs/as/)
- "Computer Systems: A Programmer's Perspective" by Bryant and O'Hallaron
- "Assembly Language for x86 Processors" by Kip Irvine
