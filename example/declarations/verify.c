#include <assert.h>
#include <limits.h>
#include <stddef.h>
#include <stdio.h>
#include "declarations.h"

/* A definition in a different translation unit resolves the extern. */
int external_value = 11;

/* Document the exact target/layout used by the checked-in assembly. */
_Static_assert(CHAR_BIT == 8, "Examples require 8-bit bytes");
_Static_assert(sizeof(short) == 2 && sizeof(int) == 4, "Expected Windows x64 widths");
_Static_assert(sizeof(long long) == 8 && sizeof(void *) == 8, "Expected x64 widths");
_Static_assert(sizeof(double) == 8 && sizeof(Count) == 4, "Expected scalar widths");
_Static_assert(offsetof(struct Record, tag) == 0, "Expected tag offset");
_Static_assert(offsetof(struct Record, count) == 4, "Expected count offset");
_Static_assert(offsetof(struct Record, code) == 8, "Expected code offset");
_Static_assert(sizeof(struct Record) == 12, "Expected padding/layout");

int main(void)
{
    const int inputs[] = {INT_MIN, -9, 0, 7, INT_MAX};
    for (unsigned int i = 0; i < sizeof inputs / sizeof inputs[0]; ++i) {
        assert(initialized_local(inputs[i]) == inputs[i]);
        assert(assigned_later(inputs[i]) == inputs[i]);
    }
    assert(unused_declaration() == 0);

    const signed char signed_values[] = {SCHAR_MIN, -1, 0, SCHAR_MAX};
    const unsigned char unsigned_values[] = {0, 127, 128, UCHAR_MAX};
    for (unsigned int i = 0; i < 4; ++i) {
        assert(signed_byte(&signed_values[i]) == signed_values[i]);
        assert(unsigned_byte(&unsigned_values[i]) == unsigned_values[i]);
    }
    assert(wide_local(LLONG_MIN) == LLONG_MIN);
    assert(wide_local(LLONG_MAX) == LLONG_MAX);
    assert(floating_local(4.0) == 6.0);
    assert(floating_local(-2.0) == -3.0);
    assert(floating_local(0.0) == 0.0);

    assert(global_zero == 0);
    assert(global_constant == 9);
    assert(read_storage() == 29);
    global_initialized = 20;
    global_zero = -4;
    external_value = 3;
    assert(read_storage() == 30);
    assert(static_local() == 1u);
    assert(static_local() == 2u);
    assert(static_local() == 3u);

    assert(const_local(-3) == 0);
    assert(const_local(5) == 8);
    assert(volatile_local(5) == 10);
    assert(volatile_local(-5) == -10);
    assert(volatile_local(0) == 0);

    const int expected_array[] = {4, 7, 9};
    const int values[] = {10, -5, 0};
    for (int i = 0; i < 3; ++i) {
        assert(array_element(i) == expected_array[i]);
        assert(pointer_element(values, i) == values[i]);
    }
    const unsigned char expected_text[] = {'c', 'a', 't', '\0'};
    for (int i = 0; i < 4; ++i) {
        assert(string_byte(i) == expected_text[i]);
        assert(literal_byte(i) == expected_text[i]);
    }

    const struct Record record = {200, 1000, -7};
    assert(record_fields(&record) == 1193);
    const struct Record limits = {UCHAR_MAX, -255, SHRT_MIN};
    assert(record_fields(&limits) == SHRT_MIN);
    printf("signed byte -1 -> %d; unsigned byte 255 -> %d\n",
           signed_byte(&signed_values[1]), unsigned_byte(&unsigned_values[3]));
    printf("Record offsets: tag=%zu count=%zu code=%zu; size=%zu\n",
           offsetof(struct Record, tag), offsetof(struct Record, count),
           offsetof(struct Record, code), sizeof(struct Record));
    puts("All declaration experiments passed.");
    return 0;
}
