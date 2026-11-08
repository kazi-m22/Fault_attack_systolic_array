#ifndef SYSTOLIC_PARAMS_H
#define SYSTOLIC_PARAMS_H

#include <ap_int.h>

// ---------------------------------------------------------------
// Array configuration
// ---------------------------------------------------------------
#define MAX_SIZE   64
#define NUM_ELEMS  (MAX_SIZE * MAX_SIZE)

// ---------------------------------------------------------------
// Data types
// ---------------------------------------------------------------
typedef ap_int<8> data_t;   // input operand type (A, B)
typedef ap_int<32> acc_t;    // accumulator / output type (C)

// ---------------------------------------------------------------
// Row-major address computation
// ---------------------------------------------------------------
inline int addr(int row, int col) {
    return row * MAX_SIZE + col;
}

// ---------------------------------------------------------------
// Top-level function prototype
// ---------------------------------------------------------------
void IS_64x64(
    data_t A_mem[NUM_ELEMS],
    data_t B_mem[NUM_ELEMS],
    acc_t  C_mem[NUM_ELEMS]
);

#endif // SYSTOLIC_PARAMS_H
