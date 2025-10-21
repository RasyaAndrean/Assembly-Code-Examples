# Assembly Language Troubleshooting Guide

This guide helps you identify and resolve common issues encountered when programming in assembly language.

## Common Compilation Errors

### "Invalid instruction operands"

**Cause**: Incorrect register or operand types
**Solution**:

- Check that you're using the correct register sizes (RAX vs EAX vs AX vs AL)
- Verify memory addressing syntax
- Ensure immediate values are within valid ranges

### "Symbol not defined"

**Cause**: Undefined labels or variables
**Solution**:

- Check spelling of labels and variables
- Ensure labels are defined before use
- Verify section declarations (.data, .text)

### "Segmentation fault" during execution

**Cause**: Invalid memory access
**Solution**:

- Check pointer arithmetic
- Verify array bounds
- Ensure proper stack management
- Validate syscall parameters

## Debugging Techniques

### Using GDB

```bash
# Compile with debug symbols
nasm -g -f elf64 program.asm -o program.o
ld program.o -o program

# Debug with GDB
gdb ./program
(gdb) break _start
(gdb) run
(gdb) stepi    # Step one instruction
(gdb) print $rax  # Print register value
(gdb) x/10x $rsp  # Examine memory
```

### Using Print Statements

Add print statements to track program flow:

```nasm
section .data
    debug_msg db "Debug point reached", 10, 0
    debug_len equ $ - debug_msg - 1

section .text
    ; ... code ...
    PRINT_STRING debug_msg, debug_len  ; Print debug message
    ; ... more code ...
```

## Platform-Specific Issues

### Linux Syscalls

**Problem**: Program exits with unexpected codes
**Solution**:

- Verify syscall numbers (rax register)
- Check argument registers (rdi, rsi, rdx, r10, r8, r9)
- Ensure proper syscall instruction

### Windows Calling Convention

**Problem**: Function calls don't work as expected
**Solution**:

- Use RCX, RDX, R8, R9 for first four arguments
- Allocate 32 bytes of shadow space on stack
- Maintain 16-byte stack alignment

## Performance Issues

### Slow Execution

**Potential Causes**:

- Excessive memory accesses
- Poor register usage
- Inefficient branching

**Solutions**:

- Use registers instead of memory when possible
- Minimize jumps and branches
- Consider instruction pairing

### Memory Access Problems

**Issues**:

- Cache misses
- Unaligned memory access
- Memory leaks

**Solutions**:

- Access memory sequentially when possible
- Align data structures to appropriate boundaries
- Properly manage stack allocation/deallocation

## Common Mistakes and Fixes

### 1. Register Preservation

**Mistake**: Not preserving callee-saved registers
**Fix**: Push/pop RBX, RBP, R12-R15 at function entry/exit

### 2. Stack Management

**Mistake**: Incorrect stack pointer manipulation
**Fix**:

```nasm
push rbp
mov rbp, rsp
sub rsp, 32    ; Allocate local variables
; ... function body ...
add rsp, 32    ; Deallocate
pop rbp
```

### 3. Memory Addressing

**Mistake**: Incorrect addressing modes
**Fix**:

```nasm
mov rax, [rbx]        ; Direct addressing
mov rax, [rbx + 8]    ; Indexed addressing
mov rax, [rbx + rcx*2 + 16]  ; Complex addressing
```

### 4. Data Types

**Mistake**: Confusing data sizes
**Fix**:

```nasm
db 0x42        ; Byte (8 bits)
dw 0x1234      ; Word (16 bits)
dd 0x12345678  ; Double word (32 bits)
dq 0x123456789ABCDEF0  ; Quad word (64 bits)
```

## Best Practices for Avoiding Issues

### Code Organization

1. Use meaningful label names
2. Comment complex sections
3. Separate data and code sections
4. Follow consistent indentation

### Register Usage

1. Understand calling conventions
2. Preserve callee-saved registers
3. Use appropriate register sizes
4. Minimize memory accesses

### Memory Management

1. Validate pointers before use
2. Check array bounds
3. Properly align data structures
4. Clean up stack allocations

## Tools for Troubleshooting

### Disassemblers

```bash
objdump -d program.o     # Disassemble object file
ndisasm program.bin      # Disassemble binary file
```

### Static Analysis

- Check for uninitialized variables
- Verify register usage
- Confirm memory access patterns

### Dynamic Analysis

- Use GDB for step-by-step execution
- Monitor register changes
- Examine memory contents

## Resources for Help

1. **Documentation**: Refer to [dokumentasi_lengkap.md](file:///D:/assembly/dokumentasi_lengkap.md) for comprehensive reference
2. **Examples**: Study working examples in the [code-examples](file:///D:/assembly/code-examples) directory
3. **Community**: Search online forums and communities for similar issues
4. **Tools**: Use debugging tools like GDB, objdump, and ndisasm

By following this guide, you should be able to identify and resolve most common assembly programming issues. Remember to start with simple examples and gradually increase complexity as you become more comfortable with the language.
