# Assembly Language Optimization Guide

This guide provides techniques and best practices for optimizing assembly language code for performance and efficiency.

## 1. Register Usage Optimization

### 1.1. Keep Frequently Used Values in Registers

Instead of repeatedly accessing memory, keep frequently used values in registers:

**Inefficient:**

```nasm
mov rax, [variable]
add rax, 10
mov [variable], rax
mov rbx, [variable]
sub rbx, 5
mov [variable], rbx
```

**Optimized:**

```nasm
mov rax, [variable]
add rax, 10
sub rax, 5
mov [variable], rax
```

### 1.2. Use Appropriate Register Sizes

Use the smallest register size that can hold your data:

```nasm
; If you only need 8-bit values
mov al, [byte_value]
add al, 10

; Instead of using full 64-bit register
mov rax, [byte_value]
add rax, 10
```

### 1.3. Leverage Specialized Registers

Use registers designed for specific purposes:

- RAX for arithmetic operations and return values
- RCX for loop counters
- RSI/RDI for string operations
- RSP/RBP for stack operations

## 2. Memory Access Optimization

### 2.1. Minimize Memory Accesses

Reduce the number of memory reads and writes:

**Inefficient:**

```nasm
mov rax, [array]
mov rbx, [array]
add rax, rbx
mov [array], rax
```

**Optimized:**

```nasm
mov rax, [array]
add rax, rax
mov [array], rax
```

### 2.2. Use Efficient Addressing Modes

Choose the most efficient addressing mode for your needs:

```nasm
; Efficient - direct register addressing
mov rax, rbx

; Efficient - direct memory addressing
mov rax, [variable]

; Efficient - indexed addressing with scale
mov rax, [array + rcx*8]

; Less efficient - complex addressing
mov rax, [array + rcx*8 + 16]
```

### 2.3. Align Data Structures

Align data structures to appropriate boundaries for better cache performance:

```nasm
section .data
    aligned_data:
        align 16            ; Align to 16-byte boundary
        my_array dd 1, 2, 3, 4
```

## 3. Instruction Selection Optimization

### 3.1. Use LEA for Arithmetic

LEA (Load Effective Address) can perform certain arithmetic operations efficiently:

```nasm
; Instead of:
mov rax, rbx
add rax, 10
shl rax, 2

; Use LEA:
lea rax, [rbx + 10]     ; rax = rbx + 10
lea rax, [rax * 4]      ; rax = rax * 4
```

### 3.2. Choose Optimal Instructions

Select instructions that accomplish tasks with fewer cycles:

**Inefficient:**

```nasm
mov rax, 0              ; Move immediate 0
```

**Optimized:**

```nasm
xor rax, rax            ; XOR register with itself (faster)
```

### 3.3. Use Conditional Moves

Conditional move instructions can avoid branch misprediction penalties:

**Inefficient (with branch):**

```nasm
cmp rax, rbx
jg .greater
mov rcx, rax
jmp .done
.greater:
mov rcx, rbx
.done:
```

**Optimized (conditional move):**

```nasm
mov rcx, rax
cmp rax, rbx
cmovg rcx, rbx          ; Move rbx to rcx if rax > rbx
```

## 4. Loop Optimization

### 4.1. Loop Unrolling

Reduce loop overhead by processing multiple elements per iteration:

**Unrolled Loop:**

```nasm
; Instead of processing one element per iteration
mov rcx, array_size
.loop:
    ; Process one element
    dec rcx
    jnz .loop

; Process four elements per iteration
mov rcx, array_size
shr rcx, 2              ; Divide by 4
.loop:
    ; Process four elements
    dec rcx
    jnz .loop
```

### 4.2. Use Decrement and Jump

Use `loop` instruction or decrement-and-jump patterns:

```nasm
; Efficient loop with RCX
mov rcx, count
.loop:
    ; Loop body
    loop .loop          ; Decrement RCX and jump if not zero

; Alternative decrement and jump
mov rcx, count
.loop:
    ; Loop body
    dec rcx
    jnz .loop
```

### 4.3. Minimize Work Inside Loops

Move invariant calculations outside loops:

**Inefficient:**

```nasm
.loop:
    mov rax, [base_addr]
    add rax, [offset]
    ; Use rax
    dec rcx
    jnz .loop
```

**Optimized:**

```nasm
mov rax, [base_addr]
add rax, [offset]
.loop:
    ; Use rax
    dec rcx
    jnz .loop
```

## 5. Branch Prediction Optimization

### 5.1. Place Likely Branches First

Structure code so the most likely path is fall-through:

```nasm
cmp rax, 0
je .rare_case           ; Jump to rare case
    ; Common path (no jump)
    jmp .done
.rare_case:
    ; Rare path
.done:
```

### 5.2. Eliminate Branches When Possible

Use arithmetic or conditional moves instead of branches:

```nasm
; Instead of branching
cmp rax, 0
je .zero
mov rbx, 1
jmp .done
.zero:
mov rbx, 0
.done:

; Use arithmetic
cmp rax, 0
setne bl                ; Set BL to 1 if not equal, 0 if equal
movzx rbx, bl           ; Zero extend to full register
```

## 6. SIMD and Vectorization

### 6.1. Use SIMD Instructions

Leverage SIMD (Single Instruction, Multiple Data) for parallel operations:

```nasm
; Process 4 32-bit integers simultaneously
movdqu xmm0, [array1]   ; Load 4 integers
movdqu xmm1, [array2]   ; Load 4 integers
paddd xmm0, xmm1        ; Add 4 pairs in parallel
movdqu [result], xmm0   ; Store results
```

### 6.2. Data Alignment for SIMD

Align data for optimal SIMD performance:

```nasm
section .data
    align 16
    simd_data dd 1, 2, 3, 4  ; 16-byte aligned for SSE
```

## 7. Cache Optimization

### 7.1. Sequential Memory Access

Access memory sequentially to improve cache locality:

```nasm
; Good - sequential access
mov rcx, array_size
mov rsi, array
.loop:
    mov rax, [rsi]      ; Access memory sequentially
    add rsi, 8          ; Move to next element
    loop .loop

; Poor - random access
mov rcx, array_size
.loop:
    ; Calculate random index
    mov rax, [array + rbx*8]  ; Random access pattern
    loop .loop
```

### 7.2. Block Processing

Process data in blocks that fit in cache:

```nasm
; Process data in cache-friendly blocks
mov rcx, total_size
mov block_size, 1024    ; Size that fits in L1 cache
.loop:
    ; Process block_size elements
    sub rcx, block_size
    ja .loop
```

## 8. Pipeline Optimization

### 8.1. Avoid Data Dependencies

Minimize dependencies between consecutive instructions:

**Inefficient:**

```nasm
mov rax, [data]
add rax, 10             ; Depends on previous instruction
mov [data], rax         ; Depends on previous instruction
mov rbx, rax            ; Depends on previous instruction
```

**Optimized:**

```nasm
mov rax, [data1]
mov rbx, [data2]        ; Independent - can execute in parallel
add rax, 10             ; Process rax
add rbx, 20             ; Process rbx in parallel
mov [data1], rax
mov [data2], rbx
```

### 8.2. Instruction Pairing

Arrange instructions to take advantage of superscalar execution:

```nasm
; Pair independent instructions
mov rax, [data1]        ; Memory load
mov rbx, [data2]        ; Memory load (can execute in parallel)
add rax, 10             ; Arithmetic
add rbx, 20             ; Arithmetic (can execute in parallel)
```

## 9. Function Call Optimization

### 9.1. Inline Small Functions

For frequently called small functions, consider inlining:

```nasm
; Instead of calling a small function repeatedly
call small_function

; Inline the function code directly
; (function body code here)
```

### 9.2. Minimize Stack Operations

Reduce stack operations in frequently called functions:

```nasm
; Preserve only registers that need to be preserved
push rbx                ; Only if rbx is modified
; Function body
pop rbx                 ; Restore only if needed
```

## 10. Compiler Optimization Hints

### 10.1. Profile-Guided Optimization

Use profiling data to optimize critical paths:

```nasm
; Mark hot paths for optimization
; (This is more relevant when working with compiler-generated assembly)
```

### 10.2. Use Appropriate Directives

Use assembler directives to help with optimization:

```nasm
section .text
    align 16            ; Align code for better cache performance
```

## Performance Measurement

### Timing Code Sections

Use high-resolution timers to measure performance:

```nasm
; Get start time
rdtsc
mov rbx, rax            ; Save start time

; Code to measure
; ...

; Get end time
rdtsc
sub rax, rbx            ; Calculate elapsed cycles
```

## Conclusion

Optimizing assembly code requires understanding both the processor architecture and the specific requirements of your application. The key principles are:

1. **Profile first** - Measure before optimizing
2. **Focus on hot paths** - Optimize the most frequently executed code
3. **Consider the trade-offs** - Balance performance with maintainability
4. **Test thoroughly** - Ensure optimizations don't introduce bugs

Remember that modern processors are highly complex, and what seems like an optimization might not always provide the expected benefits. Always measure the actual performance impact of your optimizations.
