#ifndef EXAMPLE_BASICS_H
#define EXAMPLE_BASICS_H

extern int initialized_global;
extern int zero_global;

int local_variables(int input);
int larger_signed(int a, int b);
unsigned int larger_unsigned(unsigned int a, unsigned int b);
int sum_to(int n);
int array_and_pointer(const int *values, int index);
int call_example(int a, int b);

#endif
