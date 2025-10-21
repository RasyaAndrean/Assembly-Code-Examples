# Makefile for Assembly Code Examples

# Compiler and linker settings
NASM = nasm
LD = ld
CC = gcc

# Directories
BASIC_DIR = basic
INTERMEDIATE_DIR = intermediate
ADVANCED_DIR = advanced
SYSTEM_PROGRAMMING_DIR = system-programming
EMBEDDED_DIR = embedded
PERFORMANCE_DIR = performance
DEBUGGING_DIR = debugging
SECURITY_DIR = security
HARDWARE_DIR = hardware
NETWORKING_DIR = networking
APPLICATIONS_DIR = applications
ALGORITHMS_DIR = algorithms
UTILS_DIR = utils

# Flags
NASM_FLAGS = -f elf64
LD_FLAGS =
CC_FLAGS = -no-pie

# Basic examples
BASIC_EXAMPLES = hello_world add_numbers arithmetic conditional

# Intermediate examples
INTERMEDIATE_EXAMPLES = array_sum structures testing_example

# System Programming examples (pure assembly)
SYSTEM_PROGRAMMING_ASM_EXAMPLES = advanced_dynamic_linking advanced_system_calls \
                                 advanced_interrupt_handling advanced_virtual_memory \
                                 memory_management advanced_memory_management \
                                 system_call_wrappers interrupt_handling \
                                 dynamic_linking virtual_memory

# Embedded examples (pure assembly)
EMBEDDED_ASM_EXAMPLES = embedded_systems bootloader rtos_concepts device_driver

# Performance examples (pure assembly)
PERFORMANCE_ASM_EXAMPLES = simd_example compiler_optimization benchmark \
                          performance_profiling system_performance_monitor

# Debugging examples (pure assembly)
DEBUGGING_ASM_EXAMPLES = debugging_techniques debugging_example

# Security examples (pure assembly)
SECURITY_ASM_EXAMPLES = cryptography

# Hardware examples (pure assembly)
HARDWARE_ASM_EXAMPLES = hardware_interfacing

# Networking examples (pure assembly)
NETWORKING_ASM_EXAMPLES = network_example

# Applications examples (pure assembly)
APPLICATIONS_ASM_EXAMPLES = text_editor complete_application cross_platform \
                           file_io multithreading pthread_example realtime_systems \
                           exception_handling exception_handling_advanced

# Algorithms examples (pure assembly)
ALGORITHMS_ASM_EXAMPLES = recursion string_functions floating_point

# Advanced examples (C with inline assembly)
ADVANCED_C_EXAMPLES = inline_assembly

# All targets
ALL_BASIC = $(BASIC_EXAMPLES:%=$(BASIC_DIR)/%.out)
ALL_INTERMEDIATE = $(INTERMEDIATE_EXAMPLES:%=$(INTERMEDIATE_DIR)/%.out)
ALL_SYSTEM_PROGRAMMING_ASM = $(SYSTEM_PROGRAMMING_ASM_EXAMPLES:%=$(SYSTEM_PROGRAMMING_DIR)/%.out)
ALL_EMBEDDED_ASM = $(EMBEDDED_ASM_EXAMPLES:%=$(EMBEDDED_DIR)/%.out)
ALL_PERFORMANCE_ASM = $(PERFORMANCE_ASM_EXAMPLES:%=$(PERFORMANCE_DIR)/%.out)
ALL_DEBUGGING_ASM = $(DEBUGGING_ASM_EXAMPLES:%=$(DEBUGGING_DIR)/%.out)
ALL_SECURITY_ASM = $(SECURITY_ASM_EXAMPLES:%=$(SECURITY_DIR)/%.out)
ALL_HARDWARE_ASM = $(HARDWARE_ASM_EXAMPLES:%=$(HARDWARE_DIR)/%.out)
ALL_NETWORKING_ASM = $(NETWORKING_ASM_EXAMPLES:%=$(NETWORKING_DIR)/%.out)
ALL_APPLICATIONS_ASM = $(APPLICATIONS_ASM_EXAMPLES:%=$(APPLICATIONS_DIR)/%.out)
ALL_ALGORITHMS_ASM = $(ALGORITHMS_ASM_EXAMPLES:%=$(ALGORITHMS_DIR)/%.out)
ALL_ADVANCED_C = $(ADVANCED_C_EXAMPLES:%=$(APPLICATIONS_DIR)/%.out)

.PHONY: all basic intermediate system-programming embedded performance debugging security hardware networking applications algorithms advanced clean help

# Default target
all: basic intermediate system-programming embedded performance debugging security hardware networking applications algorithms

# Build all basic examples
basic: $(ALL_BASIC)

# Build all intermediate examples
intermediate: $(ALL_INTERMEDIATE)

# Build all system programming examples
system-programming: $(ALL_SYSTEM_PROGRAMMING_ASM)

# Build all embedded examples
embedded: $(ALL_EMBEDDED_ASM)

# Build all performance examples
performance: $(ALL_PERFORMANCE_ASM)

# Build all debugging examples
debugging: $(ALL_DEBUGGING_ASM)

# Build all security examples
security: $(ALL_SECURITY_ASM)

# Build all hardware examples
hardware: $(ALL_HARDWARE_ASM)

# Build all networking examples
networking: $(ALL_NETWORKING_ASM)

# Build all applications examples
applications: $(ALL_APPLICATIONS_ASM) $(ALL_ADVANCED_C)

# Build all algorithms examples
algorithms: $(ALL_ALGORITHMS_ASM)

# Build basic examples
$(BASIC_DIR)/%.out: $(BASIC_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(BASIC_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(BASIC_DIR)/$*.o -o $@

# Build intermediate examples
$(INTERMEDIATE_DIR)/%.out: $(INTERMEDIATE_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(INTERMEDIATE_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(INTERMEDIATE_DIR)/$*.o -o $@

# Build system programming examples
$(SYSTEM_PROGRAMMING_DIR)/%.out: $(SYSTEM_PROGRAMMING_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(SYSTEM_PROGRAMMING_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(SYSTEM_PROGRAMMING_DIR)/$*.o -o $@

# Build embedded examples
$(EMBEDDED_DIR)/%.out: $(EMBEDDED_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(EMBEDDED_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(EMBEDDED_DIR)/$*.o -o $@

# Build performance examples
$(PERFORMANCE_DIR)/%.out: $(PERFORMANCE_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(PERFORMANCE_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(PERFORMANCE_DIR)/$*.o -o $@

# Build debugging examples
$(DEBUGGING_DIR)/%.out: $(DEBUGGING_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(DEBUGGING_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(DEBUGGING_DIR)/$*.o -o $@

# Build security examples
$(SECURITY_DIR)/%.out: $(SECURITY_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(SECURITY_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(SECURITY_DIR)/$*.o -o $@

# Build hardware examples
$(HARDWARE_DIR)/%.out: $(HARDWARE_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(HARDWARE_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(HARDWARE_DIR)/$*.o -o $@

# Build networking examples
$(NETWORKING_DIR)/%.out: $(NETWORKING_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(NETWORKING_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(NETWORKING_DIR)/$*.o -o $@

# Build applications examples
$(APPLICATIONS_DIR)/%.out: $(APPLICATIONS_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(APPLICATIONS_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(APPLICATIONS_DIR)/$*.o -o $@

# Build algorithms examples
$(ALGORITHMS_DIR)/%.out: $(ALGORITHMS_DIR)/%.asm
	$(NASM) $(NASM_FLAGS) $< -o $(ALGORITHMS_DIR)/$*.o
	$(LD) $(LD_FLAGS) $(ALGORITHMS_DIR)/$*.o -o $@

# Build advanced C examples with inline assembly
$(APPLICATIONS_DIR)/%.out: $(APPLICATIONS_DIR)/%.c
	$(CC) $(CC_FLAGS) $< -o $@

# Special cases for examples that require special linking

# Special case for dynamic linking example (requires libc)
$(SYSTEM_PROGRAMMING_DIR)/dynamic_linking.out: $(SYSTEM_PROGRAMMING_DIR)/dynamic_linking.asm
	$(NASM) $(NASM_FLAGS) $< -o $(SYSTEM_PROGRAMMING_DIR)/dynamic_linking.o
	$(LD) $(LD_FLAGS) $(SYSTEM_PROGRAMMING_DIR)/dynamic_linking.o -lc --dynamic-linker /lib64/ld-linux-x86-64.so.2 -o $@

# Special case for advanced dynamic linking example (requires libc)
$(SYSTEM_PROGRAMMING_DIR)/advanced_dynamic_linking.out: $(SYSTEM_PROGRAMMING_DIR)/advanced_dynamic_linking.asm
	$(NASM) $(NASM_FLAGS) $< -o $(SYSTEM_PROGRAMMING_DIR)/advanced_dynamic_linking.o
	$(LD) $(LD_FLAGS) $(SYSTEM_PROGRAMMING_DIR)/advanced_dynamic_linking.o -lc --dynamic-linker /lib64/ld-linux-x86-64.so.2 -o $@

# Special case for interrupt handling example (requires libc and gcc)
$(SYSTEM_PROGRAMMING_DIR)/interrupt_handling.out: $(SYSTEM_PROGRAMMING_DIR)/interrupt_handling.asm
	$(NASM) $(NASM_FLAGS) $< -o $(SYSTEM_PROGRAMMING_DIR)/interrupt_handling.o
	$(CC) $(CC_FLAGS) $(SYSTEM_PROGRAMMING_DIR)/interrupt_handling.o -o $@

# Special case for advanced interrupt handling example (requires libc and gcc)
$(SYSTEM_PROGRAMMING_DIR)/advanced_interrupt_handling.out: $(SYSTEM_PROGRAMMING_DIR)/advanced_interrupt_handling.asm
	$(NASM) $(NASM_FLAGS) $< -o $(SYSTEM_PROGRAMMING_DIR)/advanced_interrupt_handling.o
	$(CC) $(CC_FLAGS) $(SYSTEM_PROGRAMMING_DIR)/advanced_interrupt_handling.o -o $@

# Special case for pthread example (requires pthread library)
$(APPLICATIONS_DIR)/pthread_example.out: $(APPLICATIONS_DIR)/pthread_example.asm
	$(NASM) $(NASM_FLAGS) $< -o $(APPLICATIONS_DIR)/pthread_example.o
	$(CC) $(CC_FLAGS) $(APPLICATIONS_DIR)/pthread_example.o -lpthread -o $@

# Special case for multithreading example (requires pthread library)
$(APPLICATIONS_DIR)/multithreading.out: $(APPLICATIONS_DIR)/multithreading.asm
	$(NASM) $(NASM_FLAGS) $< -o $(APPLICATIONS_DIR)/multithreading.o
	$(CC) $(CC_FLAGS) $(APPLICATIONS_DIR)/multithreading.o -lpthread -o $@

# Clean all built files
clean:
	rm -f $(BASIC_DIR)/*.o $(BASIC_DIR)/*.out
	rm -f $(INTERMEDIATE_DIR)/*.o $(INTERMEDIATE_DIR)/*.out
	rm -f $(SYSTEM_PROGRAMMING_DIR)/*.o $(SYSTEM_PROGRAMMING_DIR)/*.out
	rm -f $(EMBEDDED_DIR)/*.o $(EMBEDDED_DIR)/*.out
	rm -f $(PERFORMANCE_DIR)/*.o $(PERFORMANCE_DIR)/*.out
	rm -f $(DEBUGGING_DIR)/*.o $(DEBUGGING_DIR)/*.out
	rm -f $(SECURITY_DIR)/*.o $(SECURITY_DIR)/*.out
	rm -f $(HARDWARE_DIR)/*.o $(HARDWARE_DIR)/*.out
	rm -f $(NETWORKING_DIR)/*.o $(NETWORKING_DIR)/*.out
	rm -f $(APPLICATIONS_DIR)/*.o $(APPLICATIONS_DIR)/*.out
	rm -f $(ALGORITHMS_DIR)/*.o $(ALGORITHMS_DIR)/*.out
	@echo "Cleaned all compiled files"

# Help target
help:
	@echo "Assembly Code Examples Makefile"
	@echo ""
	@echo "Targets:"
	@echo "  all              - Build all examples (default)"
	@echo "  basic            - Build basic examples"
	@echo "  intermediate     - Build intermediate examples"
	@echo "  system-programming - Build system programming examples"
	@echo "  embedded         - Build embedded examples"
	@echo "  performance      - Build performance examples"
	@echo "  debugging        - Build debugging examples"
	@echo "  security         - Build security examples"
	@echo "  hardware         - Build hardware examples"
	@echo "  networking       - Build networking examples"
	@echo "  applications     - Build applications examples"
	@echo "  algorithms       - Build algorithms examples"
	@echo "  clean            - Remove all compiled files"
	@echo "  help             - Show this help message"
	@echo ""
	@echo "To build a specific example:"
	@echo "  make $(BASIC_DIR)/hello_world.out"
	@echo "  make $(SYSTEM_PROGRAMMING_DIR)/advanced_system_calls.out"
