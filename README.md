# Assembly Language Documentation Project

This is an educational project providing structured Assembly language programming examples from basic to advanced levels. It covers core topics such as arithmetic, memory management, system calls, threading, floating-point operations, and optimization. The goal is to teach low-level programming concepts and best practices through practical examples.

## Project Overview

The Assembly Language Documentation Project is a comprehensive educational resource designed to help learners understand and master assembly language programming. The project contains a wide variety of examples organized by technical domain rather than difficulty level, making it easier to find relevant examples for specific areas of interest.

This project was created by Rasya Andrean as an educational resource to help people learn assembly language programming through practical examples and comprehensive documentation.

## Directory Structure

- **[code-examples/](file:///d:/assembly/code-examples)** - All assembly code examples organized by category
- **[docs/](file:///d:/assembly/docs)** - All documentation, guides, and reference materials
- **[LICENSE](file:///d:/assembly/LICENSE)** - Project license information
- **[AUTHORS](file:///d:/assembly/AUTHORS)** - List of contributors and project creators

### Code Examples Structure

The code examples are organized into specialized directories based on technical focus:

- **[basic/](file:///d:/assembly/code-examples/basic)** - Fundamental Assembly programs (4 examples)
- **[intermediate/](file:///d:/assembly/code-examples/intermediate)** - More complex constructs (3 examples)
- **[system-programming/](file:///d:/assembly/code-examples/system-programming)** - System-level programming concepts (12 examples)
- **[embedded/](file:///d:/assembly/code-examples/embedded)** - Embedded systems programming (4 examples)
- **[performance/](file:///d:/assembly/code-examples/performance)** - Performance optimization techniques (5 examples)
- **[debugging/](file:///d:/assembly/code-examples/debugging)** - Debugging and testing methodologies (3 examples)
- **[security/](file:///d:/assembly/code-examples/security)** - Security-focused examples (2 examples)
- **[hardware/](file:///d:/assembly/code-examples/hardware)** - Direct hardware interfacing (2 examples)
- **[networking/](file:///d:/assembly/code-examples/networking)** - Network programming examples (1 example)
- **[applications/](file:///d:/assembly/code-examples/applications)** - Complete applications (8 examples)
- **[algorithms/](file:///d:/assembly/code-examples/algorithms)** - Algorithm implementations (3 examples)
- **[utils/](file:///d:/assembly/code-examples/utils)** - Utility files and macros (4 files)

### Documentation Structure

All documentation is organized in the [docs/](file:///d:/assembly/docs) directory:

- **[guides/](file:///d:/assembly/docs/guides)** - Comprehensive guides and best practices
- **[references/](file:///d:/assembly/docs/references)** - Reference materials and cheat sheets
- **[tutorials/](file:///d:/assembly/docs/tutorials)** - Step-by-step learning materials
- **[reports/](file:///d:/assembly/docs/reports)** - Project development and completion reports

## Prerequisites

To use the examples in this project, you'll need:

- NASM assembler
- A linker (ld on Linux, MinGW ld on Windows)
- Basic understanding of computer architecture

## How to Compile and Run

### Using Makefile (Recommended)

```bash
# Navigate to the code-examples directory
cd code-examples

# Build all examples
make all

# Build specific categories
make basic
make intermediate
make system-programming
make embedded
# ... and so on for other categories

# Clean compiled files
make clean

# Get help
make help
```

### Manual Compilation

#### For Linux:

```bash
# Assemble (example)
nasm -f elf64 code-examples/basic/hello_world.asm -o hello_world.o

# Link
ld hello_world.o -o hello_world

# Run
./hello_world
```

#### For Windows:

```cmd
REM Assemble (example)
nasm -f win64 code-examples/basic/hello_world.asm -o hello_world.obj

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

We welcome contributions to this educational project! Feel free to:

- Add new examples
- Improve existing code
- Fix bugs
- Enhance documentation
- Suggest new topics or categories

Please open an issue or submit a pull request with your contributions.

## Authors and Contributors

See the [AUTHORS](file:///d:/assembly/AUTHORS) file for a list of contributors to this project.

## License

This project is licensed under the MIT License - see the [LICENSE](file:///d:/assembly/LICENSE) file for details.

The code is provided for educational purposes and is free to use and modify.
