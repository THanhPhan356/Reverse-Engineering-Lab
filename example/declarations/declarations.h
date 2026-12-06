#ifndef EXAMPLE_DECLARATIONS_H
#define EXAMPLE_DECLARATIONS_H

typedef unsigned int Count;

struct Record {
    unsigned char tag;
    int count;
    short code;
};

extern int global_initialized;
extern int global_zero;
extern const int global_constant;
extern int external_value;

int initialized_local(int input);
int assigned_later(int input);
int unused_declaration(void);
int signed_byte(const signed char *address);
int unsigned_byte(const unsigned char *address);
long long wide_local(long long input);
double floating_local(double input);
int read_storage(void);
Count static_local(void);
int const_local(int input);
int volatile_local(int input);
int array_element(int index);
int string_byte(int index);
int literal_byte(int index);
int pointer_element(const int *base, int index);
int record_fields(const struct Record *record);

#endif
