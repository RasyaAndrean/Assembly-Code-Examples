# Assembly Language Cheat Sheet

This cheat sheet provides quick reference information for x86-64 assembly language programming.

## Registers

### General Purpose Registers (64-bit)

```
RAX - Accumulator (arithmetic, return values)
RBX - Base (general purpose, callee-saved)
RCX - Counter (loop counter, 1st argument in Windows)
RDX - Data (arithmetic, I/O, 2nd argument in Windows)
RSI - Source Index (string operations, 2nd argument in Linux)
RDI - Destination Index (string operations, 1st argument in Linux)
RBP - Base Pointer (stack frame, callee-saved)
RSP - Stack Pointer (stack top)
R8-R15 - Additional general purpose (R8-R11 caller-saved, R12-R15 callee-saved)
```

### Register Subsets

```
64-bit: RAX    = 1000000000000000
32-bit: EAX    = 1000000000000000 (upper 32 bits zeroed)
16-bit: AX     = 10000000
 8-bit: AL/AH  = 00000000 / 10000000
```

## Instructions

### Data Movement

```
mov dest, src          ; Copy data
lea dest, [src]        ; Load effective address
movzx dest, src        ; Move with zero extend
movsx dest, src        ; Move with sign extend
```

### Arithmetic

```
add dest, src          ; dest += src
sub dest, src          ; dest -= src
imul dest, src         ; Signed multiply
mul src                ; Unsigned multiply (RAX = RAX * src)
div src                ; Unsigned divide (RAX = RDX:RAX / src)
idiv src               ; Signed divide
inc dest               ; dest++
dec dest               ; dest--
neg dest               ; dest = -dest
```

### Logical Operations

```
and dest, src          ; Bitwise AND
or dest, src           ; Bitwise OR
xor dest, src          ; Bitwise XOR
not dest               ; Bitwise NOT
shl dest, count        ; Shift left
shr dest, count        ; Shift right (logical)
sar dest, count        ; Shift right (arithmetic)
```

### Comparison & Flags

```
cmp dest, src          ; Compare (set flags)
test dest, src         ; Test (AND, set flags)
```

### Control Flow

```
jmp label              ; Unconditional jump
je/jz label            ; Jump if equal/zero
jne/jnz label          ; Jump if not equal/not zero
jl label               ; Jump if less (signed)
jg label               ; Jump if greater (signed)
jle label              ; Jump if less or equal (signed)
jge label              ; Jump if greater or equal (signed)
jb label               ; Jump if below (unsigned)
ja label               ; Jump if above (unsigned)
```

### Function Calls

```
call label             ; Call function
ret                    ; Return from function
push src               ; Push onto stack
pop dest               ; Pop from stack
```

### Loop Instructions

```
loop label             ; Decrement RCX and jump if not zero
```

## Memory Addressing Modes

```
Direct:                mov rax, [0x1000]
Register:              mov rax, rbx
Indirect:              mov rax, [rbx]
Indexed:               mov rax, [rbx + 8]
Scaled:                mov rax, [rbx + rcx*2]
Complex:               mov rax, [rbx + rcx*4 + 16]
RIP-relative:          mov rax, [rel label]
```

## Data Declaration

```
db 0x42                ; Byte (8 bits)
dw 0x1234              ; Word (16 bits)
dd 0x12345678          ; Double word (32 bits)
dq 0x123456789ABCDEF0  ; Quad word (64 bits)
times n db value       ; Repeat n times
```

## Sections

```
section .data          ; Initialized data
section .bss           ; Uninitialized data
section .text          ; Executable code
section .rodata        ; Read-only data
```

## System V AMD64 ABI (Linux)

### Calling Convention

```
Arguments: RDI, RSI, RDX, RCX, R8, R9
Return: RAX (64-bit), RDX:RAX (128-bit)
Caller-saved: RAX, RCX, RDX, RSI, RDI, R8-R11
Callee-saved: RBX, RSP, RBP, R12-R15
```

### System Calls

```
rax: syscall number
rdi: 1st argument
rsi: 2nd argument
rdx: 3rd argument
r10: 4th argument
r8:  5th argument
r9:  6th argument
```

Common syscalls:

```
0  - sys_read
1  - sys_write
2  - sys_open
3  - sys_close
60 - sys_exit
```

## Windows x64 Calling Convention

### Calling Convention

```
Arguments: RCX, RDX, R8, R9
Return: RAX
Caller-saved: RAX, RCX, RDX, R8-R11
Callee-saved: RBX, RSP, RBP, R12-R15
Shadow space: 32 bytes on stack
```

## Flags Register (RFLAGS)

```
ZF (Zero Flag)      - Set if result is zero
CF (Carry Flag)     - Set if unsigned overflow
SF (Sign Flag)      - Set if result is negative
OF (Overflow Flag) - Set if signed overflow
PF (Parity Flag)    - Set if even number of 1 bits
AF (Aux Carry)      - Set if carry from bit 3 to bit 4
```

## Common Patterns

### Function Prologue/Epilogue

```nasm
function_name:
    push rbp           ; Save old base pointer
    mov rbp, rsp       ; Set up new base pointer
    sub rsp, 32        ; Allocate local variables

    ; Function body

    add rsp, 32        ; Deallocate local variables
    pop rbp            ; Restore base pointer
    ret                ; Return
```

### Loop

```nasm
mov rcx, count         ; Initialize counter
.loop:
    ; Loop body
    loop .loop         ; Decrement RCX and jump if not zero
```

### Conditional

```nasm
cmp rax, rbx           ; Compare values
je .equal              ; Jump if equal
    ; Not equal code
    jmp .done
.equal:
    ; Equal code
.done:
```

### String Copy

```nasm
lea rsi, [src]         ; Source address
lea rdi, [dst]         ; Destination address
mov rcx, len           ; Length
rep movsb              ; Copy string
```

## Useful Instructions

### REP Prefix

```
rep movsb              ; Move string byte
rep stosb              ; Store string byte
rep cmpsb              ; Compare string byte
```

### Conditional Moves

```
cmovg rax, rbx         ; Move if greater
cmovl rax, rbx         ; Move if less
cmove rax, rbx         ; Move if equal
```

## Debugging Tips

### GDB Commands

```
break label            ; Set breakpoint
run                    ; Run program
stepi                  ; Step one instruction
nexti                  ; Next instruction
print $rax             ; Print register
x/10x $rsp             ; Examine memory
disassemble function   ; Disassemble function
info registers         ; Show all registers
```

## Optimization Tips

1. **Register Usage**: Keep frequently used values in registers
2. **Memory Access**: Minimize memory accesses
3. **Branch Prediction**: Place likely branches first
4. **Instruction Pairing**: Avoid data dependencies
5. **Alignment**: Align data and code for better performance

This cheat sheet covers the most commonly used assembly language elements and should serve as a quick reference during development.
