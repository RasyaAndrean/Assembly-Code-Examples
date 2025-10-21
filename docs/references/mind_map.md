# Assembly Language Mind Map

This document provides a visual overview of assembly language programming concepts in a hierarchical format.

## Assembly Language Programming

### Fundamentals

- Definition: Low-level programming language
- Relationship to machine code
- One-to-one instruction mapping
- Platform-specific syntax

### Architecture

#### x86-64 (Intel/AMD)

- Registers
  - General Purpose (RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP, R8-R15)
  - Special Purpose (RIP, RFLAGS)
  - Floating Point (XMM, YMM, ZMM)
- Register Subsets (64-bit, 32-bit, 16-bit, 8-bit)
- Memory Addressing Modes
- Instruction Set

#### ARM64

- Registers (X0-X30, SP, LR, PC)
- NEON/FP Registers (V0-V31)
- Instruction Set

### Syntax Formats

#### Intel Syntax

- Destination first: `MOV RAX, RBX`
- Square brackets for memory: `MOV RAX, [RBX]`

#### AT&T Syntax (GNU)

- Source first: `movq %rbx, %rax`
- Dollar sign for immediates: `movq $10, %rax`
- Percent sign for registers: `%rax`

### Instructions

#### Data Movement

- MOV, LEA, MOVZX, MOVSX
- PUSH, POP
- XCHG (exchange)

#### Arithmetic

- ADD, SUB, MUL, IMUL, DIV, IDIV
- INC, DEC, NEG
- ADC, SBB (with carry)

#### Logical

- AND, OR, XOR, NOT
- SHL, SHR, SAL, SAR (shifts)
- ROL, ROR (rotates)

#### Comparison

- CMP, TEST
- SETcc instructions

#### Control Flow

- JMP (unconditional)
- JE/JZ, JNE/JNZ (equality)
- JL, JG, JLE, JGE (signed comparison)
- JB, JA, JBE, JAE (unsigned comparison)
- JC, JNC (carry)
- LOOP, LOOPE, LOOPNE

#### Function Calls

- CALL, RET
- Stack management
- Parameter passing
- Return values

### Memory Management

#### Sections

- .text (executable code)
- .data (initialized data)
- .bss (uninitialized data)
- .rodata (read-only data)

#### Data Types

- db (byte), dw (word), dd (dword), dq (qword)
- Arrays and structures
- Alignment considerations

#### Addressing Modes

- Direct, Register, Indirect
- Indexed, Base + Index
- Scaled Indexing
- RIP-relative

### Program Structure

#### Basic Components

- Data section
- Text section
- Entry point (\_start)
- System calls

#### Functions

- Calling conventions
- Stack frames
- Parameter passing
- Return values
- Register preservation

#### Linking

- Object files
- Symbol resolution
- Static vs dynamic linking

### System Interface

#### Linux Syscalls

- Register usage (RAX, RDI, RSI, RDX, R10, R8, R9)
- Common syscalls (read, write, exit, open, close)
- Syscall instruction

#### Windows API

- Calling convention (RCX, RDX, R8, R9)
- Shadow space
- Stack alignment

### Debugging & Development

#### Tools

- Assemblers (NASM, GAS)
- Linkers (ld)
- Debuggers (GDB, LLDB)
- Disassemblers (objdump, ndisasm)

#### Debugging Techniques

- GDB commands
- Register examination
- Memory inspection
- Breakpoints
- Step execution

### Optimization

#### Performance Considerations

- Register usage
- Memory access patterns
- Instruction selection
- Pipeline efficiency
- Branch prediction

#### Techniques

- Loop unrolling
- Register blocking
- SIMD instructions
- Cache optimization
- Avoiding stalls

### Advanced Topics

#### Floating Point

- SSE instructions
- AVX instructions
- Data movement (MOVSS, MOVSD)
- Arithmetic (ADDSS, ADDSD)
- Comparisons (UCOMISS, UCOMISD)

#### Vector Processing

- Packed operations
- Data parallelism
- Intrinsics
- Performance benefits

#### Memory Management

- Dynamic allocation
- Heap management
- Garbage collection interfaces
- Memory protection

#### Concurrency

- Atomic operations
- Locks and synchronization
- Thread-local storage
- SIMD parallelism

### Best Practices

#### Code Organization

- Naming conventions
- Section organization
- Commenting standards
- Modular design

#### Safety

- Buffer overflow prevention
- Pointer validation
- Stack protection
- Input sanitization

#### Maintainability

- Documentation
- Testing strategies
- Version control
- Code reviews

### Applications

#### System Programming

- Operating systems
- Device drivers
- Boot loaders
- Firmware

#### Embedded Systems

- Microcontrollers
- Real-time systems
- IoT devices
- Automotive systems

#### Performance-Critical Code

- Game engines
- Signal processing
- Cryptography
- Scientific computing

#### Reverse Engineering

- Binary analysis
- Malware analysis
- Vulnerability research
- Software compatibility

This mind map provides a comprehensive overview of assembly language programming concepts, from basic fundamentals to advanced applications. It can be used as a study guide or reference for understanding the relationships between different aspects of assembly programming.
