#include "loops.h"

int for_complete(int n)
{
    int total = 0;
    for (int i = 1; i <= n; ++i) {
        total += i;
    }
    return total;
}

int for_no_init(int n)
{
    int total = 0;
    int i = 1;
    for (; i <= n; ++i) {
        total += i;
    }
    return total;
}

int for_no_condition(int n)
{
    int total = 0;
    for (int i = 1; ; ++i) {
        if (i > n) {
            break;
        }
        total += i;
    }
    return total;
}

int for_no_update(int n)
{
    int total = 0;
    for (int i = 1; i <= n; ) {
        total += i;
        ++i;
    }
    return total;
}

int for_no_init_condition(int n)
{
    int total = 0;
    int i = 1;
    for (; ; ++i) {
        if (i > n) {
            break;
        }
        total += i;
    }
    return total;
}

int for_no_init_update(int n)
{
    int total = 0;
    int i = 1;
    for (; i <= n; ) {
        total += i;
        ++i;
    }
    return total;
}

int for_no_condition_update(int n)
{
    int total = 0;
    for (int i = 1; ; ) {
        if (i > n) {
            break;
        }
        total += i;
        ++i;
    }
    return total;
}

int for_empty_header(int n)
{
    int total = 0;
    int i = 1;
    for (;;) {
        if (i > n) {
            break;
        }
        total += i;
        ++i;
    }
    return total;
}

int while_sum(int n)
{
    int total = 0;
    int i = 1;
    while (i <= n) {
        total += i;
        ++i;
    }
    return total;
}

int while_with_break(int n)
{
    int total = 0;
    int i = 1;
    while (1) {
        if (i > n) {
            break;
        }
        total += i;
        ++i;
    }
    return total;
}

/* No update of i: the observation budget alone stops this demonstration. */
int observe_no_update(int n, int *trace, int capacity)
{
    int count = 0;
    for (int i = 1; i <= n; ) {
        trace[count++] = i;
        if (count == capacity) {
            break;
        }
    }
    return count;
}

/* No problem-specific stop condition: capacity limits the observation. */
int observe_no_condition(unsigned int *trace, int capacity)
{
    int count = 0;
    for (unsigned int i = 1; ; ++i) {
        trace[count++] = i;
        if (count == capacity) {
            break;
        }
    }
    return count;
}
