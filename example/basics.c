#include "basics.h"

int initialized_global = 7;
int zero_global;

int local_variables(int input)
{
    int offset = 3;
    int result = input + offset;
    return result;
}

int larger_signed(int a, int b)
{
    if (a > b) {
        return a;
    } else {
        return b;
    }
}

unsigned int larger_unsigned(unsigned int a, unsigned int b)
{
    if (a > b) {
        return a;
    } else {
        return b;
    }
}

/* Learning input range: 0 <= n <= 1000 (no signed overflow). */
int sum_to(int n)
{
    int total = 0;
    for (int i = 1; i <= n; ++i) {
        total += i;
    }
    return total;
}

/* The caller supplies a valid pointer and an in-bounds index. */
int array_and_pointer(const int *values, int index)
{
    int local[3] = {4, 7, 9};
    return local[1] + values[index];
}

int call_example(int a, int b)
{
    return larger_signed(a, b) + 1;
}
