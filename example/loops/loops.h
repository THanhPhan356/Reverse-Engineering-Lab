#ifndef EXAMPLE_LOOPS_H
#define EXAMPLE_LOOPS_H

/* Sum functions use the learning input range 0 <= n <= 1000. */
int for_complete(int n);
int for_no_init(int n);
int for_no_condition(int n);
int for_no_update(int n);
int for_no_init_condition(int n);
int for_no_init_update(int n);
int for_no_condition_update(int n);
int for_empty_header(int n);
int while_sum(int n);
int while_with_break(int n);

/* Bounded observation: trace must hold capacity entries; capacity >= 1. */
int observe_no_update(int n, int *trace, int capacity);
int observe_no_condition(unsigned int *trace, int capacity);

#endif
