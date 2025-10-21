# Assembly Language Flashcards

This file contains key concepts and information formatted as flashcards for review and study.

## Card Set 1: Registers

### Card 1

**Front**: What are the 8 general-purpose 64-bit registers in x86-64?
**Back**: RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP

### Card 2

**Front**: What are the additional general-purpose registers in x86-64?
**Back**: R8, R9, R10, R11, R12, R13, R14, R15

### Card 3

**Front**: What are the special-purpose registers in x86-64?
**Back**: RIP (Instruction Pointer), RFLAGS (Flags Register)

### Card 4

**Front**: What are the floating-point registers in x86-64 SSE?
**Back**: XMM0, XMM1, XMM2, ..., XMM15 (128-bit each)

### Card 5

**Front**: What are the register subsets for RAX?
**Back**: RAX (64-bit), EAX (32-bit), AX (16-bit), AL/AH (8-bit)

## Card Set 2: Instructions

### Card 6

**Front**: What does the MOV instruction do?
**Back**: Copies data from source to destination without affecting flags

### Card 7

**Front**: What does the LEA instruction do?
**Back**: Loads the effective address of a memory operand into a register

### Card 8

**Front**: What is the difference between MUL and IMUL?
**Back**: MUL is unsigned multiplication, IMUL is signed multiplication

### Card 9

**Front**: What does the DIV instruction do?
**Back**: Performs unsigned division: RAX = RDX:RAX / operand, remainder in RDX

### Card 10

**Front**: What does the CMP instruction do?
**Back**: Subtracts source from destination but doesn't store result, only sets flags

### Card 11

**Front**: What does the TEST instruction do?
**Back**: Performs bitwise AND but doesn't store result, only sets flags

### Card 12

**Front**: What is the difference between SHL and SHR?
**Back**: SHL shifts left (multiply by powers of 2), SHR shifts right (divide by powers of 2, logical)

### Card 13

**Front**: What does the SAR instruction do?
**Back**: Shifts right with sign extension (arithmetic right shift)

### Card 14

**Front**: What does the LOOP instruction do?
**Back**: Decrements RCX and jumps to label if RCX is not zero

## Card Set 3: Control Flow

### Card 15

**Front**: What is the difference between JE and JZ?
**Back**: No difference - both jump if Zero Flag is set (equal/zero)

### Card 16

**Front**: What is the difference between JL and JB?
**Back**: JL is for signed comparison, JB is for unsigned comparison

### Card 17

**Front**: What does JG check for?
**Back**: Jumps if first operand is greater than second (signed comparison)

### Card 18

**Front**: What does JA check for?
**Back**: Jumps if first operand is above second (unsigned comparison)

## Card Set 4: Memory Addressing

### Card 19

**Front**: What are the basic memory addressing modes?
**Back**: Direct, register, indirect, indexed, base + index, scaled indexing

### Card 20

**Front**: How do you write direct addressing in Intel syntax?
**Back**: MOV RAX, [0x1000]

### Card 21

**Front**: How do you write indexed addressing?
**Back**: MOV RAX, [RBX + 8]

### Card 22

**Front**: How do you write scaled indexing?
**Back**: MOV RAX, [RBX + RCX*2]

### Card 23

**Front**: How do you write complex addressing?
**Back**: MOV RAX, [RBX + RCX*4 + 16]

## Card Set 5: Data Types

### Card 24

**Front**: What does DB declare?
**Back**: Byte (8 bits)

### Card 25

**Front**: What does DW declare?
**Back**: Word (16 bits)

### Card 26

**Front**: What does DD declare?
**Back**: Double word (32 bits)

### Card 27

**Front**: What does DQ declare?
**Back**: Quad word (64 bits)

### Card 28

**Front**: How do you declare an array of 10 zeros?
**Back**: zeros: dd 0 times 10

## Card Set 6: Sections

### Card 29

**Front**: What is the .text section used for?
**Back**: Executable code

### Card 30

**Front**: What is the .data section used for?
**Back**: Initialized data

### Card 31

**Front**: What is the .bss section used for?
**Back**: Uninitialized data (zero-initialized at startup)

### Card 32

**Front**: What is the .rodata section used for?
**Back**: Read-only data

## Card Set 7: System Interface

### Card 33

**Front**: What registers are used for Linux syscalls?
**Back**: RAX (syscall number), RDI, RSI, RDX, R10, R8, R9 (arguments)

### Card 34

**Front**: What is the syscall number for sys_write?
**Back**: 1

### Card 35

**Front**: What is the syscall number for sys_exit?
**Back**: 60

### Card 36

**Front**: What registers are used for Windows x64 parameters?
**Back**: RCX, RDX, R8, R9

## Card Set 8: Calling Conventions

### Card 37

**Front**: What are the Linux calling convention parameter registers?
**Back**: RDI, RSI, RDX, RCX, R8, R9

### Card 38

**Front**: What registers must be preserved in Linux (callee-saved)?
**Back**: RBX, RSP, RBP, R12, R13, R14, R15

### Card 39

**Front**: What registers don't need to be preserved (caller-saved)?
**Back**: RAX, RCX, RDX, RSI, RDI, R8, R9, R10, R11

### Card 40

**Front**: What is shadow space in Windows x64?
**Back**: 32 bytes of stack space that must be allocated by the caller

## Card Set 9: Stack Operations

### Card 41

**Front**: What does PUSH do?
**Back**: Decrements RSP by 8 and stores value at [RSP]

### Card 42

**Front**: What does POP do?
**Back**: Loads value from [RSP] and increments RSP by 8

### Card 43

**Front**: What is the stack direction in x86-64?
**Back**: Grows downward (toward lower addresses)

### Card 44

**Front**: What register points to the top of the stack?
**Back**: RSP (Stack Pointer)

## Card Set 10: Flags Register

### Card 45

**Front**: What does ZF indicate?
**Back**: Zero Flag - set if result is zero

### Card 46

**Front**: What does CF indicate?
**Back**: Carry Flag - set if unsigned overflow

### Card 47

**Front**: What does SF indicate?
**Back**: Sign Flag - set if result is negative

### Card 48

**Front**: What does OF indicate?
**Back**: Overflow Flag - set if signed overflow

## Card Set 11: Function Structure

### Card 49

**Front**: What is the function prologue?
**Back**: PUSH RBP; MOV RBP, RSP; SUB RSP, size

### Card 50

**Front**: What is the function epilogue?
**Back**: ADD RSP, size; POP RBP; RET

### Card 51

**Front**: What does CALL do?
**Back**: Pushes return address onto stack and jumps to function

### Card 52

**Front**: What does RET do?
**Back**: Pops return address from stack and jumps to it

## Card Set 12: Optimization

### Card 53

**Front**: How can you quickly zero a register?
**Back**: XOR RAX, RAX

### Card 54

**Front**: What is the benefit of using registers over memory?
**Back**: Registers are much faster to access than memory

### Card 55

**Front**: What should you consider for branch prediction?
**Back**: Place the most likely branch path first

### Card 56

**Front**: How can you avoid pipeline stalls?
**Back**: Avoid data dependencies between consecutive instructions

## Card Set 13: Debugging

### Card 57

**Front**: What GDB command sets a breakpoint?
**Back**: break label

### Card 58

**Front**: What GDB command steps one instruction?
**Back**: stepi

### Card 59

**Front**: What GDB command prints a register value?
**Back**: print $rax

### Card 60

**Front**: What GDB command examines memory?
**Back**: x/10x $rsp

This set of flashcards covers the essential concepts of assembly language programming and can be used for self-testing and review. Each card focuses on a specific concept or piece of information that is important to remember when working with assembly language.
