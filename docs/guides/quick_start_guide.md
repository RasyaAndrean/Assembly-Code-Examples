# Quick Start Guide: Assembly Language Programming

This guide will help you get started with assembly language programming in just 5 minutes.

## Prerequisites

- A computer with Windows, Linux, or macOS
- Basic understanding of computer architecture
- Familiarity with any programming language

## Step 1: Install Required Tools

### For Windows:

1. Download and install NASM from https://www.nasm.us/
2. Install MinGW or Visual Studio with C++ tools for linker

### For Linux:

```bash
# Ubuntu/Debian
sudo apt-get install nasm build-essential

# CentOS/RHEL/Fedora
sudo yum install nasm gcc
```

### For macOS:

```bash
# Using Homebrew
brew install nasm
```

## Step 2: Write Your First Program

Create a file named `hello.asm` with the following content:

```nasm
section .data
    msg db "Hello, Assembly!", 0xA, 0

section .text
    global _start

_start:
    ; Write syscall
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, msg        ; message
    mov rdx, 17         ; message length
    syscall

    ; Exit syscall
    mov rax, 60         ; sys_exit
    mov rdi, 0          ; exit status
    syscall
```

## Step 3: Assemble and Run

### For Linux:

```bash
nasm -f elf64 hello.asm -o hello.o
ld hello.o -o hello
./hello
```

### For Windows:

```cmd
nasm -f win64 hello.asm -o hello.obj
ld hello.obj -o hello.exe
hello.exe
```

You should see "Hello, Assembly!" printed to the console.

## Key Concepts to Remember

1. **Registers** - Fast storage locations in the CPU
2. **Instructions** - Basic operations the CPU can perform
3. **Memory** - Where data is stored
4. **Syscalls** - Requests to the operating system

## Next Steps

1. Experiment with the provided examples in the [code-examples](file:///D:/assembly/code-examples) directory
2. Read the full documentation in [dokumentasi_lengkap.md](file:///D:/assembly/dokumentasi_lengkap.md)
3. Practice with the progressive examples (basic → intermediate → advanced)

## Common Beginner Mistakes

- Forgetting to link object files
- Incorrect syscall numbers
- Wrong register usage
- Memory addressing errors

## Resources

- Check the [code-examples](file:///D:/assembly/code-examples) directory for more examples
- Refer to [dokumentasi_lengkap.md](file:///D:/assembly/dokumentasi_lengkap.md) for comprehensive documentation
- Use the [quality_checklist.md](file:///D:/assembly/quality_checklist.md) to ensure your code follows best practices

Happy coding!
