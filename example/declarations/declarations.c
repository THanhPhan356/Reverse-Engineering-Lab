#include "declarations.h"

int global_initialized = 7;
int global_zero;
const int global_constant = 9;
static int internal_value = 2;
/* external_value is only declared here; verify.c supplies its definition. */

int initialized_local(int input)
{
    int value = input;
    return value;
}

int assigned_later(int input)
{
    int value;
    value = input;
    return value;
}

int unused_declaration(void)
{
    int unused;
    (void)sizeof unused; /* sizeof(int) does not read unused. */
    return 0;
}

int signed_byte(const signed char *address)
{
    signed char value = *address;
    return value;
}

int unsigned_byte(const unsigned char *address)
{
    unsigned char value = *address;
    return value;
}

long long wide_local(long long input)
{
    long long value = input;
    return value;
}

double floating_local(double input)
{
    double factor = 1.5;
    return input * factor;
}

int read_storage(void)
{
    return global_initialized + global_zero + global_constant
         + internal_value + external_value;
}

Count static_local(void)
{
    static Count visits;
    ++visits;
    return visits;
}

int const_local(int input)
{
    const int offset = 3;
    return input + offset;
}

int volatile_local(int input)
{
    volatile int value = input;
    return value + value;
}

/* Caller supplies index 0..2. */
int array_element(int index)
{
    int values[3] = {4, 7, 9};
    return values[index];
}

/* Caller supplies index 0..3, including the terminating null character. */
int string_byte(int index)
{
    const char text[] = "cat";
    return (unsigned char)text[index];
}

/* Same index domain, but text is a pointer to a string literal. */
int literal_byte(int index)
{
    const char *text = "cat";
    return (unsigned char)text[index];
}

/* Caller supplies a valid array and an in-bounds index. */
int pointer_element(const int *base, int index)
{
    const int *pointer = base;
    return pointer[index];
}

/* Caller supplies a valid Record; the sum must fit in int. */
int record_fields(const struct Record *record)
{
    return record->tag + record->count + record->code;
}
