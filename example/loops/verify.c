#include <assert.h>
#include <stdio.h>
#include "loops.h"

int main(void)
{
    const struct {
        const char *name;
        int (*run)(int);
    } experiments[] = {
        {"for_complete", for_complete},
        {"for_no_init", for_no_init},
        {"for_no_condition", for_no_condition},
        {"for_no_update", for_no_update},
        {"for_no_init_condition", for_no_init_condition},
        {"for_no_init_update", for_no_init_update},
        {"for_no_condition_update", for_no_condition_update},
        {"for_empty_header", for_empty_header},
        {"while_sum", while_sum},
        {"while_with_break", while_with_break}
    };

    for (unsigned int test = 0; test < sizeof experiments / sizeof experiments[0]; ++test) {
        for (int n = 0; n <= 1000; ++n) {
            assert(experiments[test].run(n) == n * (n + 1) / 2);
        }
        printf("%-25s n=0 -> %d, n=3 -> %d\n", experiments[test].name,
               experiments[test].run(0), experiments[test].run(3));
    }

    int stuck[5] = {0};
    unsigned int unchecked[5] = {0};
    assert(observe_no_update(3, stuck, 5) == 5);
    assert(observe_no_update(0, stuck, 5) == 0);
    assert(observe_no_condition(unchecked, 5) == 5);
    for (int i = 0; i < 5; ++i) {
        assert(stuck[i] == 1);
        assert(unchecked[i] == (unsigned int)i + 1u);
    }
    int single = 0;
    unsigned int unsigned_single = 0;
    assert(observe_no_update(3, &single, 1) == 1 && single == 1);
    assert(observe_no_condition(&unsigned_single, 1) == 1 && unsigned_single == 1u);

    printf("no update, n=3:          %d %d %d %d %d (budget stop)\n",
           stuck[0], stuck[1], stuck[2], stuck[3], stuck[4]);
    printf("no condition:            %u %u %u %u %u (budget stop)\n",
           unchecked[0], unchecked[1], unchecked[2], unchecked[3], unchecked[4]);
    puts("All loop experiments passed.");
    return 0;
}
