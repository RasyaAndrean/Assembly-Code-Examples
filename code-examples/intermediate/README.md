# Intermediate Assembly Examples

This directory contains intermediate-level assembly language programs that demonstrate more complex concepts and programming patterns.

## Examples

1. **[array_sum.asm](file:///D:/assembly/code-examples/intermediate/array_sum.asm)** - A program that calculates the sum of elements in an array using loops
2. **[structures.asm](file:///D:/assembly/code-examples/intermediate/structures.asm)** - A program that demonstrates working with structured data and memory organization
3. **[testing_example.asm](file:///D:/assembly/code-examples/intermediate/testing_example.asm)** - A program that demonstrates how to use the testing framework

## How to Compile and Run

### For Linux (using NASM and ld):

```bash
# Assemble the code
nasm -f elf64 array_sum.asm -o array_sum.o

# Link the object file
ld array_sum.o -o array_sum

# Run the executable
./array_sum
```

### For Windows (using NASM and MinGW ld):

```cmd
REM Assemble the code
nasm -f win64 array_sum.asm -o array_sum.obj

REM Link the object file
ld array_sum.obj -o array_sum.exe

REM Run the executable
array_sum.exe
```

## Requirements

- NASM (Netwide Assembler)
- A linker (ld on Linux, MinGW ld on Windows)
- Understanding of basic assembly concepts

## Learning Objectives

After studying these examples, you should understand:

- Loop constructs in assembly
- Array manipulation
- Memory addressing modes
- Register preservation
- Control flow structures
- The LOOP instruction
- Working with data structures
