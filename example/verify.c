#include <assert.h>
#include <limits.h>
#include <stdio.h>
#include "basics.h"

int main(void)
{
    assert(initialized_global == 7);
    assert(zero_global == 0);
    assert(local_variables(-3) == 0);
    assert(local_variables(0) == 3);
    assert(local_variables(12) == 15);

    const int signed_cases[][2] = {
        {8, 3}, {3, 8}, {5, 5}, {-2, -9}, {-9, -2},
        {-1, 1}, {INT_MIN, INT_MAX}, {INT_MAX, INT_MIN}
    };
    for (unsigned int i = 0; i < sizeof signed_cases / sizeof signed_cases[0]; ++i) {
        int a = signed_cases[i][0];
        int b = signed_cases[i][1];
        assert(larger_signed(a, b) == (a > b ? a : b));
    }
    assert(larger_unsigned(0u, UINT_MAX) == UINT_MAX);
    assert(larger_unsigned(UINT_MAX, 0u) == UINT_MAX);
    assert(larger_unsigned(5u, 5u) == 5u);

    for (int n = 0; n <= 1000; ++n) {
        assert(sum_to(n) == n * (n + 1) / 2);
    }

    const int values[] = {10, -5, 0};
    assert(array_and_pointer(values, 0) == 17);
    assert(array_and_pointer(values, 1) == 2);
    assert(array_and_pointer(values, 2) == 7);
    assert(call_example(8, 3) == 9);
    assert(call_example(-4, -2) == -1);
    puts("All examples passed.");
    return 0;
}
