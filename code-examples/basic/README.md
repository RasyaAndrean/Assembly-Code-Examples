# Basic Assembly Examples

This directory contains basic assembly language programs that demonstrate fundamental concepts.

## Examples

1. **[hello_world.asm](file:///D:/assembly/code-examples/basic/hello_world.asm)** - A simple "Hello, World!" program that prints text to the console
2. **[add_numbers.asm](file:///D:/assembly/code-examples/basic/add_numbers.asm)** - A program that performs basic arithmetic operations
3. **[conditional.asm](file:///D:/assembly/code-examples/basic/conditional.asm)** - A program that demonstrates conditional execution based on number comparison
4. **[arithmetic.asm](file:///D:/assembly/code-examples/basic/arithmetic.asm)** - A program that demonstrates all basic arithmetic operations (add, subtract, multiply, divide)

## How to Compile and Run

### For Linux (using NASM and ld):

```bash
# Assemble the code
nasm -f elf64 hello_world.asm -o hello_world.o

# Link the object file
ld hello_world.o -o hello_world

# Run the executable
./hello_world
```

### For Windows (using NASM and MinGW ld):

```cmd
REM Assemble the code
nasm -f win64 hello_world.asm -o hello_world.obj

REM Link the object file
ld hello_world.obj -o hello_world.exe

REM Run the executable
hello_world.exe
```

## Requirements

- NASM (Netwide Assembler)
- A linker (ld on Linux, MinGW ld on Windows)
- Basic understanding of command-line tools

## Learning Objectives

After studying these examples, you should understand:

- Basic assembly syntax
- Data section vs text section
- System calls for I/O operations
- Register usage
- Memory addressing
- Program structure and flow
