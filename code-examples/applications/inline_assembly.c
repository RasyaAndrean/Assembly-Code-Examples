/*
 * inline_assembly.c - Example of inline assembly in C
 * This demonstrates how to use assembly code within C programs
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Function to demonstrate basic inline assembly
int add_numbers(int a, int b) {
  int result;

  // Basic inline assembly to add two numbers
  asm volatile("addl %1, %0"
               : "=r"(result) // Output: result in a register
               : "r"(a),
                 "0"(b) // Inputs: a in register, b in same register as output
  );

  return result;
}

// Function to demonstrate memory operations
void copy_memory(char *src, char *dst, size_t len) {
  // Use inline assembly to copy memory
  asm volatile("cld\n\t"                         // Clear direction flag
               "rep movsb"                       // Copy bytes
               : "=D"(dst), "=S"(src), "=c"(len) // Updated registers
               : "0"(dst), "1"(src), "2"(len)    // Initial values
               : "memory"                        // Memory clobber
  );
}

// Function to demonstrate SIMD operations
void vector_add(float *a, float *b, float *result, int count) {
  // Process 4 elements at a time using SSE
  for (int i = 0; i < count; i += 4) {
    asm volatile("movups (%1), %%xmm0\n\t"  // Load 4 floats from a
                 "movups (%2), %%xmm1\n\t"  // Load 4 floats from b
                 "addps %%xmm1, %%xmm0\n\t" // Add them
                 "movups %%xmm0, (%0)"      // Store result
                 :
                 : "r"(result + i), "r"(a + i), "r"(b + i)
                 : "xmm0", "xmm1");
  }
}

// Function to demonstrate performance counter reading
unsigned long long get_cycle_count() {
  unsigned int low, high;

  // Read time stamp counter
  asm volatile("rdtsc" : "=a"(low), "=d"(high));

  return ((unsigned long long)high << 32) | low;
}

// Function to demonstrate atomic operations
int atomic_increment(volatile int *value) {
  int result;

  // Atomic increment using lock prefix
  asm volatile("movl $1, %0\n\t"
               "lock xaddl %0, (%1)"
               : "=r"(result)
               : "r"(value)
               : "memory");

  return result + 1;
}

// Function to demonstrate CPU feature detection
int check_sse_support() {
  unsigned int eax, ebx, ecx, edx;

  // CPUID instruction to check SSE support
  asm volatile("cpuid" : "=a"(eax), "=b"(ebx), "=c"(ecx), "=d"(edx) : "a"(1));

  // Check if SSE bit (bit 25) is set in EDX
  return (edx >> 25) & 1;
}

// Function to demonstrate floating-point operations
double fast_sqrt(double x) {
  double result;

  // Fast square root approximation using SSE
  asm volatile("movsd %1, %%xmm0\n\t"
               "sqrtsd %%xmm0, %%xmm0\n\t"
               "movsd %%xmm0, %0"
               : "=m"(result)
               : "m"(x)
               : "xmm0");

  return result;
}

// Main function
int main() {
  printf("Inline Assembly Examples\n");
  printf("=======================\n\n");

  // Test basic arithmetic
  int sum = add_numbers(15, 25);
  printf("15 + 25 = %d\n", sum);

  // Test memory copy
  char source[] = "Hello, Inline Assembly!";
  char destination[100];
  copy_memory(source, destination, strlen(source) + 1);
  printf("Copied string: %s\n", destination);

  // Test vector addition
  float a[] = {1.0, 2.0, 3.0, 4.0};
  float b[] = {5.0, 6.0, 7.0, 8.0};
  float result[4];

  vector_add(a, b, result, 4);
  printf("Vector addition results: ");
  for (int i = 0; i < 4; i++) {
    printf("%.1f ", result[i]);
  }
  printf("\n");

  // Test cycle counting
  unsigned long long start = get_cycle_count();
  // Do some work
  for (int i = 0; i < 1000; i++) {
    sum += i;
  }
  unsigned long long end = get_cycle_count();
  printf("Cycles for 1000 additions: %llu\n", end - start);

  // Test atomic operations
  volatile int counter = 0;
  int old_value = atomic_increment(&counter);
  printf("Atomic increment: %d -> %d\n", old_value - 1, counter);

  // Test CPU feature detection
  if (check_sse_support()) {
    printf("SSE support detected\n");
  } else {
    printf("SSE support not detected\n");
  }

  // Test fast square root
  double sqrt_result = fast_sqrt(16.0);
  printf("Square root of 16: %.2f\n", sqrt_result);

  printf("\nAll inline assembly examples completed successfully!\n");
  return 0;
}
