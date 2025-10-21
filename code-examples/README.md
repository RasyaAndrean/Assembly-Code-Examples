# Assembly Code Examples

This repository contains a collection of assembly language examples organized by difficulty level and category to help you learn assembly programming progressively.

## Directory Structure

- **[basic/](file:///D:/assembly/code-examples/basic/)** - Simple programs for beginners (4 examples)
- **[intermediate/](file:///D:/assembly/code-examples/intermediate/)** - Programs with more complex concepts (3 examples)
- **[advanced/](file:///D:/assembly/code-examples/advanced/)** - Complex programs demonstrating advanced techniques (0 examples - moved to specialized directories)
- **[system-programming/](file:///D:/assembly/code-examples/system-programming/)** - System-level programming concepts (12 examples)
- **[embedded/](file:///D:/assembly/code-examples/embedded/)** - Embedded systems programming (4 examples)
- **[performance/](file:///D:/assembly/code-examples/performance/)** - Performance optimization techniques (5 examples)
- **[debugging/](file:///D:/assembly/code-examples/debugging/)** - Debugging and testing methodologies (3 examples)
- **[security/](file:///D:/assembly/code-examples/security/)** - Security-focused examples (2 examples)
- **[hardware/](file:///D:/assembly/code-examples/hardware/)** - Direct hardware interfacing (2 examples)
- **[networking/](file:///D:/assembly/code-examples/networking/)** - Network programming examples (1 example)
- **[applications/](file:///D:/assembly/code-examples/applications/)** - Complete applications (8 examples)
- **[algorithms/](file:///D:/assembly/code-examples/algorithms/)** - Algorithm implementations (3 examples)
- **[utils/](file:///D:/assembly/code-examples/utils/)** - Utility files and macros (4 files)

## Prerequisites

- NASM assembler
- A linker (ld on Linux, MinGW ld on Windows)
- Basic understanding of computer architecture

## How to Compile and Run

### Using Makefile (Recommended)

```bash
# Build all examples
make all

# Build specific categories
make basic
make intermediate
make system-programming
make embedded
make performance
make debugging
make security
make hardware
make networking
make applications
make algorithms

# Clean compiled files
make clean

# Get help
make help
```

### Manual Compilation

#### For Linux:

```bash
# Assemble (example)
nasm -f elf64 basic/hello_world.asm -o hello_world.o

# Link
ld hello_world.o -o hello_world

# Run
./hello_world
```

#### For Windows:

```cmd
REM Assemble (example)
nasm -f win64 basic/hello_world.asm -o hello_world.obj

REM Link
ld hello_world.obj -o hello_world.exe

REM Run
hello_world.exe
```

## Learning Path

1. Start with the **basic** examples to understand fundamental concepts
2. Move to **intermediate** examples to learn about loops, arrays, and more complex data structures
3. Explore specialized categories based on your interests:
   - **system-programming** for OS-level concepts
   - **embedded** for microcontroller programming
   - **performance** for optimization techniques
   - **security** for cryptographic operations
   - **hardware** for device interfacing
   - **applications** for complete programs
4. Use the **utils** directory for helpful macros and utilities

## Contributing

Feel free to contribute by adding new examples, improving existing code, or fixing bugs. See [CONTRIBUTING.md](file:///d:/assembly/CONTRIBUTING.md) for details.

## Authors and Contributors

See the [AUTHORS](file:///d:/assembly/AUTHORS) file for a list of contributors to this project.

## License

This code is provided for educational purposes and is free to use and modify. See [LICENSE](file:///d:/assembly/LICENSE) for details.
