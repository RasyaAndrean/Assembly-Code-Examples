# Assembly Language Interview Questions

This document contains technical interview questions related to assembly language programming, organized by difficulty level and topic.

## Basic Concepts

### 1. What is assembly language and how does it differ from high-level languages?

**Answer**: Assembly language is a low-level programming language that has a strong correspondence with machine code instructions. Each assembly instruction typically translates directly to one machine code instruction, whereas high-level languages require compilation or interpretation to convert to machine code.

### 2. Explain the relationship between assembly language and machine code.

**Answer**: Assembly language is a human-readable representation of machine code. Each assembly instruction corresponds to a specific machine code instruction, but assembly uses mnemonics and symbols instead of binary numbers.

### 3. What are registers and why are they important?

**Answer**: Registers are small, fast storage locations within the CPU. They are important because they provide the fastest access to data during computation, much faster than accessing data from memory.

### 4. Describe the different types of registers in x86-64 architecture.

**Answer**:

- General Purpose: RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP, R8-R15
- Special Purpose: RIP (instruction pointer), RFLAGS (flags register)
- Floating Point: XMM0-XMM15 (SSE), YMM0-YMM15 (AVX), ZMM0-ZMM31 (AVX-512)

### 5. What is the difference between RAX, EAX, AX, AH, and AL?

**Answer**: These are different parts of the same 64-bit register:

- RAX: Full 64-bit register
- EAX: Lower 32 bits of RAX
- AX: Lower 16 bits of RAX
- AH: Upper 8 bits of AX
- AL: Lower 8 bits of AX

## Instructions and Operations

### 6. Explain the MOV instruction and its common uses.

**Answer**: MOV copies data from source to destination. Common uses include:

```nasm
mov rax, rbx      ; Register to register
mov rax, 10       ; Immediate to register
mov [rax], rbx    ; Register to memory
mov rax, [rbx]    ; Memory to register
```

### 7. What is the difference between ADD and SUB instructions?

**Answer**: ADD performs addition (dest = dest + src), while SUB performs subtraction (dest = dest - src). Both modify the flags register based on the result.

### 8. Explain the purpose of CMP and TEST instructions.

**Answer**:

- CMP (compare) subtracts the source from the destination but doesn't store the result, only sets flags
- TEST performs a bitwise AND operation but doesn't store the result, only sets flags
  Both are used before conditional jumps.

### 9. What are the different types of jump instructions?

**Answer**:

- Unconditional: JMP
- Conditional: JE, JNE, JL, JG, JLE, JGE, JB, JA, JZ, JNZ, etc.
- Function calls: CALL, RET

### 10. How do LOOP instructions work?

**Answer**: LOOP decrements the RCX register and jumps to a label if RCX is not zero. It's used for implementing loops with a counter.

## Memory Management

### 11. Explain different memory addressing modes.

**Answer**:

- Direct: mov rax, [0x1000]
- Register: mov rax, rbx
- Indirect: mov rax, [rbx]
- Indexed: mov rax, [rbx + 8]
- Base + Index + Scale: mov rax, [rbx + rcx*2]
- RIP-relative: mov rax, [rel label]

### 12. What is the stack and how is it used in assembly?

**Answer**: The stack is a region of memory that grows downward and is used for:

- Function call management (return addresses)
- Local variable storage
- Parameter passing
- Temporary data storage
  Managed using PUSH/POP instructions and RSP register.

### 13. Explain stack frame organization.

**Answer**: A stack frame contains:

- Return address (pushed by CALL)
- Saved base pointer (RBP)
- Local variables
- Parameters (in some calling conventions)
- Temporary storage

### 14. What is the difference between .data, .bss, and .text sections?

**Answer**:

- .data: Initialized data
- .bss: Uninitialized data (zero-initialized at startup)
- .text: Executable code

### 15. How do you declare different data types in assembly?

**Answer**:

```nasm
db 0x42        ; Byte (8 bits)
dw 0x1234      ; Word (16 bits)
dd 0x12345678  ; Double word (32 bits)
dq 0x123456789ABCDEF0  ; Quad word (64 bits)
```

## System Interface

### 16. How do system calls work in Linux x86-64?

**Answer**: System calls are made by:

1. Placing syscall number in RAX
2. Placing arguments in RDI, RSI, RDX, R10, R8, R9
3. Executing the `syscall` instruction

### 17. What are the common Linux system calls?

**Answer**:

- sys_read (0): Read from file descriptor
- sys_write (1): Write to file descriptor
- sys_open (2): Open file
- sys_close (3): Close file
- sys_exit (60): Terminate process

### 18. Explain calling conventions.

**Answer**: Calling conventions define:

- How parameters are passed (registers or stack)
- Which registers must be preserved
- Who cleans up the stack
- How return values are passed

System V AMD64 ABI (Linux):

- Parameters: RDI, RSI, RDX, RCX, R8, R9
- Caller-saved: RAX, RCX, RDX, RSI, RDI, R8-R11
- Callee-saved: RBX, RSP, RBP, R12-R15

### 19. What is the purpose of the RBP register?

**Answer**: RBP (Base Pointer) is used as a frame pointer to reference local variables and parameters within a function. It provides a stable reference point within the stack frame.

### 20. How do you implement function calls in assembly?

**Answer**:

```nasm
call function_name  ; Pushes return address, jumps to function
; Function executes...
ret                 ; Pops return address, jumps back
```

## Advanced Topics

### 21. What are SIMD instructions and when would you use them?

**Answer**: SIMD (Single Instruction, Multiple Data) instructions operate on multiple data elements simultaneously. Used for:

- Vector/matrix operations
- Image processing
- Cryptography
- Scientific computing
  Examples: SSE, AVX instructions.

### 22. Explain pipeline optimization in assembly.

**Answer**: Pipeline optimization involves:

- Avoiding data dependencies between consecutive instructions
- Using instructions that can execute in parallel
- Minimizing branch mispredictions
- Keeping the pipeline full

### 23. What is branch prediction and how can you optimize for it?

**Answer**: Branch prediction is a CPU feature that guesses the outcome of conditional branches to keep the pipeline full. Optimization:

- Place the most likely branch path first
- Use conditional move instructions when possible
- Minimize unpredictable branches

### 24. How do you handle floating-point operations in assembly?

**Answer**: Use XMM registers and SSE instructions:

```nasm
movsd xmm0, [num1]    ; Load double precision
addsd xmm0, xmm1      ; Add double precision
movsd [result], xmm0  ; Store result
```

### 25. What are some debugging techniques for assembly code?

**Answer**:

- Use GDB for step-by-step execution
- Print register values and memory contents
- Use objdump to disassemble and verify code
- Add debug print statements
- Check for proper stack management

## Practical Coding Questions

### 26. Write assembly code to swap two variables without using a temporary variable.

```nasm
; Using XOR swap
xor rax, rbx
xor rbx, rax
xor rax, rbx
```

### 27. Implement a loop that calculates the sum of numbers from 1 to n.

```nasm
mov rcx, n        ; Counter
xor rax, rax      ; Sum = 0
.loop:
    add rax, rcx  ; Add counter to sum
    loop .loop    ; Decrement rcx and jump if not zero
```

### 28. Write a function to find the maximum of two numbers.

```nasm
; Parameters: RDI = first number, RSI = second number
; Returns: RAX = maximum
max:
    cmp rdi, rsi
    jg .first
    mov rax, rsi
    ret
.first:
    mov rax, rdi
    ret
```

### 29. Implement string length calculation.

```nasm
; Parameter: RDI = string address
; Returns: RAX = string length
strlen:
    xor rax, rax      ; Clear counter
.loop:
    cmp byte [rdi], 0 ; Check for null terminator
    je .done
    inc rax           ; Increment counter
    inc rdi           ; Move to next character
    jmp .loop
.done:
    ret
```

### 30. How would you optimize this code?

```nasm
mov rax, [addr1]
add rax, [addr2]
mov [addr3], rax
```

**Answer**: The code is already reasonably optimized. Possible improvements:

- If values are used multiple times, keep them in registers
- Ensure data is aligned for better memory access
- Consider if the values could be computed at compile time

This collection of interview questions covers the essential topics in assembly language programming and should help prepare for technical interviews in systems programming, embedded development, or performance-critical applications.
