# Assembly Language Migration Guide

This guide helps developers transition from high-level languages to assembly language programming, and also covers migrations between different assembly syntaxes and platforms.

## Migration from High-Level Languages

### From C/C++

#### Conceptual Differences

**C Code:**

```c
int add(int a, int b) {
    return a + b;
}

int main() {
    int result = add(5, 3);
    return 0;
}
```

**Equivalent Assembly:**

```nasm
section .text
    global main

; Function: add(int a, int b)
; Parameters: RDI = a, RSI = b
; Returns: RAX = result
add:
    push rbp
    mov rbp, rsp

    mov rax, rdi        ; Load first parameter
    add rax, rsi        ; Add second parameter

    pop rbp
    ret

main:
    push rbp
    mov rbp, rsp

    mov rdi, 5          ; First argument
    mov rsi, 3          ; Second argument
    call add            ; Call function
    ; Result now in RAX

    mov rax, 0          ; Return 0

    pop rbp
    ret
```

#### Key Migration Points:

1. **Manual Memory Management**: No automatic allocation/deallocation
2. **Explicit Register Usage**: Must manage registers manually
3. **Function Calling**: Must follow calling conventions precisely
4. **Stack Management**: Manual stack frame setup and teardown
5. **No Built-in Types**: Must implement data structures manually

### From Python

#### Conceptual Differences

**Python Code:**

```python
def calculate_average(numbers):
    return sum(numbers) / len(numbers)

numbers = [1, 2, 3, 4, 5]
avg = calculate_average(numbers)
print(f"Average: {avg}")
```

**Assembly Equivalent (Conceptual):**

```nasm
section .data
    numbers dq 1, 2, 3, 4, 5
    count equ 5
    format db "Average: %f", 10, 0

section .text
    global _start

; Function to calculate sum of array
; Parameters: RDI = array address, RSI = count
; Returns: RAX = sum
calculate_sum:
    xor rax, rax        ; Initialize sum to 0
    xor rcx, rcx        ; Initialize counter to 0

.sum_loop:
    cmp rcx, rsi        ; Compare counter with count
    jge .sum_done       ; If counter >= count, done

    mov rbx, [rdi + rcx*8]  ; Load array element
    add rax, rbx        ; Add to sum
    inc rcx             ; Increment counter
    jmp .sum_loop

.sum_done:
    ret

_start:
    mov rdi, numbers    ; Array address
    mov rsi, count      ; Array count
    call calculate_sum  ; Calculate sum
    ; RAX now contains sum

    ; Division would require floating-point operations
    ; Implementation details omitted for brevity

    ; Exit program
    mov rax, 60
    mov rdi, 0
    syscall
```

#### Key Migration Points:

1. **No Dynamic Typing**: All types must be explicitly managed
2. **No Garbage Collection**: Manual memory management required
3. **No Built-in Data Structures**: Lists, dictionaries must be implemented
4. **No Automatic Type Conversion**: Explicit conversions needed
5. **No Exception Handling**: Error handling must be manual

## Migration Between Assembly Syntaxes

### Intel to AT&T Syntax

#### MOV Instruction

**Intel Syntax:**

```nasm
mov rax, rbx        ; Move RBX to RAX
mov rax, 10         ; Move immediate to register
mov [rax], rbx      ; Move register to memory
mov rax, [rbx]      ; Move memory to register
```

**AT&T Syntax:**

```gas
movq %rbx, %rax     # Move RBX to RAX
movq $10, %rax      # Move immediate to register
movq %rbx, (%rax)   # Move register to memory
movq (%rbx), %rax   # Move memory to register
```

#### Key Differences:

1. **Operand Order**: Intel (dest, src) vs AT&T (src, dest)
2. **Register Prefix**: Intel (no prefix) vs AT&T (% prefix)
3. **Immediate Prefix**: Intel (no prefix) vs AT&T ($ prefix)
4. **Memory Brackets**: Intel ([expr]) vs AT&T ((expr))
5. **Instruction Suffixes**: Intel (no suffixes) vs AT&T (suffixes for size)

### x86 to ARM64 Migration

#### Basic Operations

**x86-64:**

```nasm
mov rax, rbx        ; Move
add rax, rbx        ; Add
sub rax, rbx        ; Subtract
```

**ARM64:**

```arm
mov x0, x1          ; Move
add x0, x0, x1      ; Add (dest, src1, src2)
sub x0, x0, x1      ; Subtract (dest, src1, src2)
```

#### Key Differences:

1. **Register Names**: x86 (RAX-R15) vs ARM64 (X0-X30)
2. **Instruction Format**: x86 (2 operands) vs ARM64 (3 operands)
3. **Addressing Modes**: Different syntax and capabilities
4. **Calling Conventions**: Different parameter passing registers
5. **System Calls**: Different syscall mechanisms

## Platform Migration

### Linux to Windows Migration

#### System Calls

**Linux:**

```nasm
; Write to stdout
mov rax, 1          ; sys_write
mov rdi, 1          ; stdout
mov rsi, msg        ; message
mov rdx, len        ; length
syscall
```

**Windows:**

```nasm
; Write to stdout (simplified)
; Uses Windows API functions
; Requires linking with appropriate libraries
```

#### Calling Conventions

**Linux (System V AMD64 ABI):**

- Parameters: RDI, RSI, RDX, RCX, R8, R9
- Caller-saved: RAX, RCX, RDX, RSI, RDI, R8-R11
- Callee-saved: RBX, RSP, RBP, R12-R15

**Windows x64:**

- Parameters: RCX, RDX, R8, R9
- Shadow space: 32 bytes on stack
- Caller-saved: RAX, RCX, RDX, R8-R11
- Callee-saved: RBX, RSP, RBP, R12-R15

### 32-bit to 64-bit Migration

#### Register Differences

**32-bit x86:**

- Registers: EAX, EBX, ECX, EDX, ESI, EDI, EBP, ESP
- Address space: 4GB

**64-bit x86-64:**

- Registers: RAX-R15 (64-bit), with 32-bit subsets
- Address space: Up to 256TB

#### Key Migration Points:

1. **Register Names**: EAX → RAX, etc.
2. **Address Space**: Much larger addressable space
3. **Instruction Set**: Additional instructions available
4. **Calling Conventions**: Different parameter passing
5. **Memory Model**: Different addressing capabilities

## Migration Best Practices

### 1. Start Simple

Begin with basic operations and gradually add complexity:

1. Simple arithmetic operations
2. Memory access patterns
3. Function calls
4. Data structures
5. System interface

### 2. Understand the Target Platform

Before migrating:

- Study the target architecture documentation
- Understand the calling conventions
- Learn the available instructions
- Familiarize with system interfaces

### 3. Use Tools for Assistance

- Disassemblers to understand generated code
- Debuggers to trace execution
- Profilers to identify performance bottlenecks
- Static analysis tools to catch errors

### 4. Maintain Compatibility

When migrating existing code:

- Keep the same interface where possible
- Test thoroughly with edge cases
- Verify performance characteristics
- Document changes and rationale

### 5. Optimize Gradually

- Profile before optimizing
- Focus on hot paths
- Measure impact of changes
- Avoid premature optimization

## Common Migration Pitfalls

### 1. Incorrect Register Usage

**Problem**: Using caller-saved registers without preservation
**Solution**: Follow calling conventions strictly

### 2. Memory Management Errors

**Problem**: Buffer overflows, memory leaks
**Solution**: Careful bounds checking, proper allocation/deallocation

### 3. Endianness Issues

**Problem**: Data interpretation differences between platforms
**Solution**: Explicit byte-order handling when needed

### 4. Alignment Issues

**Problem**: Performance penalties or crashes on strict alignment architectures
**Solution**: Ensure proper data alignment

### 5. System Interface Differences

**Problem**: Syscalls, library functions vary between platforms
**Solution**: Abstract system dependencies where possible

## Migration Tools and Resources

### Disassemblers

- **objdump**: For examining object files and binaries
- **ndisasm**: For disassembling flat binary files
- **IDA Pro**: Professional disassembler with advanced features

### Debuggers

- **GDB**: GNU debugger for Linux
- **LLDB**: LLVM debugger
- **WinDbg**: Windows debugger

### Performance Tools

- **perf**: Linux performance analysis tool
- **VTune**: Intel performance profiler
- ** Instruments**: macOS performance tools

### Documentation

- **Intel Software Developer Manuals**: Comprehensive x86-64 reference
- **ARM Architecture Reference Manual**: ARM64 documentation
- **System V AMD64 ABI**: Linux calling convention specification
- **Microsoft x64 Calling Convention**: Windows calling convention

This migration guide provides a roadmap for transitioning to assembly language programming or moving between different assembly environments. The key to successful migration is understanding the fundamental differences between platforms and gradually building up your knowledge and skills.
