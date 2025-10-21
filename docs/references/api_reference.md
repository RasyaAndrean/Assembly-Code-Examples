# Assembly Language API Reference

This document serves as a reference for assembly language instructions, directives, and system interfaces.

## Core Instructions Reference

### Data Movement Instructions

#### MOV - Move Data

**Syntax**: `MOV destination, source`
**Description**: Copies data from source operand to destination operand
**Affected Flags**: None
**Examples**:

```nasm
mov rax, rbx        ; Register to register
mov rax, 10         ; Immediate to register
mov [rax], rbx      ; Register to memory
mov rax, [rbx]      ; Memory to register
```

#### LEA - Load Effective Address

**Syntax**: `LEA destination, source`
**Description**: Loads the effective address of the source operand into destination
**Affected Flags**: None
**Examples**:

```nasm
lea rax, [rbx + 8]  ; Load address of RBX + 8
lea rax, [rel label] ; Load relative address
```

#### MOVZX/MOVSX - Move with Extend

**Syntax**: `MOVZX/MOVSX destination, source`
**Description**: Move with zero/sign extension
**Affected Flags**: None
**Examples**:

```nasm
movzx rax, al       ; Zero extend 8-bit to 64-bit
movsx rax, ax       ; Sign extend 16-bit to 64-bit
```

### Arithmetic Instructions

#### ADD - Add

**Syntax**: `ADD destination, source`
**Description**: Adds source operand to destination operand
**Affected Flags**: CF, OF, SF, ZF, AF, PF
**Examples**:

```nasm
add rax, rbx        ; RAX = RAX + RBX
add rax, 10         ; RAX = RAX + 10
```

#### SUB - Subtract

**Syntax**: `SUB destination, source`
**Description**: Subtracts source operand from destination operand
**Affected Flags**: CF, OF, SF, ZF, AF, PF
**Examples**:

```nasm
sub rax, rbx        ; RAX = RAX - RBX
sub rax, 5          ; RAX = RAX - 5
```

#### MUL/IMUL - Multiply

**Syntax**: `MUL/IMUL source` or `IMUL destination, source`
**Description**: Unsigned/signed multiplication
**Affected Flags**: CF, OF (MUL/IMUL with one operand), others unchanged
**Examples**:

```nasm
mul rbx             ; RDX:RAX = RAX * RBX (unsigned)
imul rbx            ; RDX:RAX = RAX * RBX (signed)
imul rax, rbx       ; RAX = RAX * RBX (signed, two operand)
```

#### DIV/IDIV - Divide

**Syntax**: `DIV/IDIV source`
**Description**: Unsigned/signed division
**Affected Flags**: Undefined
**Examples**:

```nasm
div rbx             ; RAX = RDX:RAX / RBX, RDX = remainder (unsigned)
idiv rbx            ; RAX = RDX:RAX / RBX, RDX = remainder (signed)
```

#### INC/DEC - Increment/Decrement

**Syntax**: `INC/DEC destination`
**Description**: Increments/decrements operand by 1
**Affected Flags**: OF, SF, ZF, AF, PF (not CF)
**Examples**:

```nasm
inc rax             ; RAX++
dec rbx             ; RBX--
```

### Logical Instructions

#### AND/OR/XOR - Bitwise Operations

**Syntax**: `AND/OR/XOR destination, source`
**Description**: Performs bitwise AND/OR/XOR operation
**Affected Flags**: CF=0, OF=0, SF, ZF, PF (AF undefined)
**Examples**:

```nasm
and rax, 0xFF       ; Mask lower 8 bits
or rax, rbx         ; Bitwise OR
xor rax, rax        ; Zero register (common idiom)
```

#### NOT - Bitwise NOT

**Syntax**: `NOT destination`
**Description**: Performs bitwise NOT operation
**Affected Flags**: None
**Examples**:

```nasm
not rax             ; Bitwise complement
```

#### SHL/SHR/SAL/SAR - Shift Operations

**Syntax**: `SHL/SHR/SAL/SAR destination, count`
**Description**: Shifts bits left or right
**Affected Flags**: CF, OF (for single shifts), SF, ZF, PF (AF undefined)
**Examples**:

```nasm
shl rax, 2          ; Shift left by 2 (multiply by 4)
shr rax, 1          ; Shift right by 1 (divide by 2, logical)
sar rax, 1          ; Arithmetic right shift
```

### Comparison and Test Instructions

#### CMP - Compare

**Syntax**: `CMP destination, source`
**Description**: Compares operands by subtraction (result not stored)
**Affected Flags**: CF, OF, SF, ZF, AF, PF
**Examples**:

```nasm
cmp rax, rbx        ; Compare RAX and RBX
cmp rax, 0          ; Compare RAX with zero
```

#### TEST - Test

**Syntax**: `TEST destination, source`
**Description**: Performs bitwise AND (result not stored)
**Affected Flags**: CF=0, OF=0, SF, ZF, PF (AF undefined)
**Examples**:

```nasm
test rax, rax       ; Test if RAX is zero
test rax, 1         ; Test if least significant bit is set
```

### Control Flow Instructions

#### JMP - Jump

**Syntax**: `JMP destination`
**Description**: Unconditional jump to destination
**Affected Flags**: None
**Examples**:

```nasm
jmp label           ; Jump to label
jmp rax             ; Jump to address in RAX
```

#### Conditional Jumps

**Syntax**: `Jcc destination`
**Description**: Jump based on condition codes
**Affected Flags**: None
**Examples**:

```nasm
je label            ; Jump if equal (ZF=1)
jne label           ; Jump if not equal (ZF=0)
jl label            ; Jump if less (SF ≠ OF)
jg label            ; Jump if greater (ZF=0 and SF=OF)
jb label            ; Jump if below (unsigned, CF=1)
ja label            ; Jump if above (unsigned, CF=0 and ZF=0)
```

#### LOOP - Loop

**Syntax**: `LOOP destination`
**Description**: Decrement RCX and jump if not zero
**Affected Flags**: None (decrements RCX)
**Examples**:

```nasm
mov rcx, 10         ; Initialize counter
.loop:
    ; Loop body
    loop .loop      ; Decrement RCX and jump if not zero
```

### Function Call Instructions

#### CALL - Call Procedure

**Syntax**: `CALL destination`
**Description**: Pushes return address and jumps to destination
**Affected Flags**: None
**Examples**:

```nasm
call function       ; Call function by name
call rax            ; Call function by address
```

#### RET - Return

**Syntax**: `RET`
**Description**: Pops return address and jumps to it
**Affected Flags**: None
**Examples**:

```nasm
ret                 ; Return from function
```

#### PUSH/POP - Stack Operations

**Syntax**: `PUSH/POP operand`
**Description**: Push/pop operand to/from stack
**Affected Flags**: None
**Examples**:

```nasm
push rax            ; Push RAX onto stack
pop rbx             ; Pop top of stack into RBX
```

## System Interface Reference

### Linux System Calls (x86-64)

#### Common Syscalls

| Syscall Number | Name           | Description               | Registers                                                   |
| -------------- | -------------- | ------------------------- | ----------------------------------------------------------- |
| 0              | sys_read       | Read from file descriptor | RDI=fd, RSI=buf, RDX=count                                  |
| 1              | sys_write      | Write to file descriptor  | RDI=fd, RSI=buf, RDX=count                                  |
| 2              | sys_open       | Open file                 | RDI=filename, RSI=flags, RDX=mode                           |
| 3              | sys_close      | Close file descriptor     | RDI=fd                                                      |
| 9              | sys_mmap       | Map memory                | RDI=addr, RSI=length, RDX=prot, R10=flags, R8=fd, R9=offset |
| 12             | sys_brk        | Change data segment size  | RDI=addr                                                    |
| 60             | sys_exit       | Terminate process         | RDI=status                                                  |
| 231            | sys_exit_group | Terminate all threads     | RDI=status                                                  |

#### Syscall Usage

```nasm
; Write to stdout
mov rax, 1          ; sys_write
mov rdi, 1          ; stdout file descriptor
mov rsi, msg        ; buffer address
mov rdx, len        ; buffer length
syscall             ; invoke syscall
```

### Windows API (x64)

#### Calling Convention

- Parameters passed in RCX, RDX, R8, R9
- 32 bytes of shadow space required on stack
- 16-byte stack alignment before CALL
- Caller must clean up stack

#### Common Windows Functions

| Function     | Description       | Parameters                                                                                        |
| ------------ | ----------------- | ------------------------------------------------------------------------------------------------- |
| ExitProcess  | Terminate process | RCX=exit code                                                                                     |
| WriteConsole | Write to console  | RCX=hConsole, RDX=lpBuffer, R8=nNumberOfCharsToWrite, R9=lpNumberOfCharsWritten, Stack=lpReserved |
| ReadConsole  | Read from console | RCX=hConsole, RDX=lpBuffer, R8=nNumberOfCharsToRead, R9=lpNumberOfCharsRead, Stack=pInputControl  |

## Assembler Directives Reference

### Section Directives

```nasm
section .text       ; Executable code section
section .data       ; Initialized data section
section .bss        ; Uninitialized data section
section .rodata     ; Read-only data section
```

### Data Declaration Directives

```nasm
db 0x42             ; Define byte
dw 0x1234           ; Define word (16 bits)
dd 0x12345678       ; Define double word (32 bits)
dq 0x123456789ABCDEF0 ; Define quad word (64 bits)
dt 0x123456789ABCDEF01234 ; Define ten bytes (80-bit)
```

### String and Array Declarations

```nasm
msg db 'Hello, World!', 0  ; Null-terminated string
nums dd 1, 2, 3, 4, 5      ; Array of double words
zeros dd 0 times 100       ; 100 zero-initialized double words
```

### Symbol and Label Directives

```nasm
global _start       ; Make symbol global
extern printf       ; Declare external symbol
equ EQU 10          ; Define constant
```

## Register Reference

### x86-64 Registers

#### General Purpose Registers (64-bit)

| Register | 64-bit | 32-bit   | 16-bit   | 8-bit (low) | 8-bit (high) |
| -------- | ------ | -------- | -------- | ----------- | ------------ |
| RAX      | RAX    | EAX      | AX       | AL          | AH           |
| RBX      | RBX    | EBX      | BX       | BL          | BH           |
| RCX      | RCX    | ECX      | CX       | CL          | CH           |
| RDX      | RDX    | EDX      | DX       | DL          | DH           |
| RSI      | RSI    | ESI      | SI       | SIL         | -            |
| RDI      | RDI    | EDI      | DI       | DIL         | -            |
| RBP      | RBP    | EBP      | BP       | BPL         | -            |
| RSP      | RSP    | ESP      | SP       | SPL         | -            |
| R8-R15   | R8-R15 | R8D-R15D | R8W-R15W | R8B-R15B    | -            |

#### Special Purpose Registers

| Register               | Name                | Description                                    |
| ---------------------- | ------------------- | ---------------------------------------------- |
| RIP                    | Instruction Pointer | Points to next instruction                     |
| RFLAGS                 | Flags Register      | Contains status flags                          |
| CS, DS, ES, SS, FS, GS | Segment Registers   | Memory segmentation (largely unused in 64-bit) |

#### Floating Point Registers

| Register Set | Count | Size     | Description       |
| ------------ | ----- | -------- | ----------------- |
| XMM0-XMM15   | 16    | 128 bits | SSE registers     |
| YMM0-YMM15   | 16    | 256 bits | AVX registers     |
| ZMM0-ZMM31   | 32    | 512 bits | AVX-512 registers |

### ARM64 Registers

#### General Purpose Registers

| Register | Description                      |
| -------- | -------------------------------- |
| X0-X30   | 64-bit general purpose registers |
| W0-W30   | 32-bit views of X0-X30           |
| SP       | Stack Pointer                    |
| LR       | Link Register (return address)   |
| PC       | Program Counter                  |

#### Floating Point Registers

| Register | Description                   |
| -------- | ----------------------------- |
| V0-V31   | 128-bit NEON/FP registers     |
| D0-D31   | 64-bit double precision views |
| S0-S31   | 32-bit single precision views |
| H0-H31   | 16-bit half precision views   |
| B0-B31   | 8-bit views                   |

## Memory Addressing Reference

### Addressing Modes

#### Direct Addressing

```nasm
mov rax, [0x1000]   ; Load from absolute address
```

#### Register Addressing

```nasm
mov rax, rbx        ; Move register value
```

#### Indirect Addressing

```nasm
mov rax, [rbx]      ; Load from address in RBX
```

#### Indexed Addressing

```nasm
mov rax, [rbx + 8]  ; Load from RBX + offset
```

#### Base + Index + Scale

```nasm
mov rax, [rbx + rcx*2]  ; Load from RBX + (RCX * 2)
```

#### Complex Addressing

```nasm
mov rax, [rbx + rcx*4 + 16]  ; Load from RBX + (RCX * 4) + 16
```

#### RIP-Relative Addressing

```nasm
lea rax, [rel label] ; Load relative address
mov rax, [rel data]  ; Load relative data address
```

## Calling Convention Reference

### System V AMD64 ABI (Linux)

#### Parameter Passing

1. RDI - First integer argument
2. RSI - Second integer argument
3. RDX - Third integer argument
4. RCX - Fourth integer argument
5. R8 - Fifth integer argument
6. R9 - Sixth integer argument
7. Stack - Additional arguments (right to left)

#### Return Values

- RAX - Primary return value (64-bit)
- RDX:RAX - 128-bit return value

#### Register Preservation

**Callee-Saved (Must Preserve)**:

- RBX, RSP, RBP, R12-R15

**Caller-Saved (Not Preserved)**:

- RAX, RCX, RDX, RSI, RDI, R8-R11

### Microsoft x64 Calling Convention (Windows)

#### Parameter Passing

1. RCX - First argument
2. RDX - Second argument
3. R8 - Third argument
4. R9 - Fourth argument
5. Stack - Additional arguments (right to left)

#### Shadow Space

- 32 bytes must be allocated on stack by caller
- Used for register spilling

#### Register Preservation

**Callee-Saved (Must Preserve)**:

- RBX, RSP, RBP, R12-R15

**Caller-Saved (Not Preserved)**:

- RAX, RCX, RDX, R8-R11

## Optimization Reference

### Performance Tips

#### Register Usage

1. Keep frequently used values in registers
2. Minimize memory accesses
3. Use appropriate register sizes
4. Consider register allocation

#### Memory Access

1. Access memory sequentially when possible
2. Align data structures to appropriate boundaries
3. Use cache-friendly access patterns
4. Minimize cache misses

#### Instruction Selection

1. Choose the most efficient instructions
2. Use vector instructions (SSE, AVX) for parallel operations
3. Avoid complex addressing modes when simple ones suffice
4. Consider instruction pairing

#### Branch Prediction

1. Place likely branches first
2. Minimize unpredictable branches
3. Use conditional move instructions when appropriate
4. Structure code for predictable execution paths

This API reference provides a comprehensive guide to assembly language instructions, system interfaces, and best practices. It serves as a quick reference for developers working with assembly language code.
