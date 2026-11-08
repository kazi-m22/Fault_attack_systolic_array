#include "systolic_params.h"

void IS_64x64(
    data_t A_mem[NUM_ELEMS],
    data_t B_mem[NUM_ELEMS],
    acc_t  C_mem[NUM_ELEMS]
) {
#pragma HLS INTERFACE ap_ctrl_hs port=return
#pragma HLS INTERFACE bram port=A_mem
#pragma HLS INTERFACE bram port=B_mem
#pragma HLS INTERFACE bram port=C_mem

    data_t localA[MAX_SIZE][MAX_SIZE];
    data_t localB[MAX_SIZE][MAX_SIZE];
    acc_t  localC[MAX_SIZE][MAX_SIZE];

    // Only the dimension being unrolled (k) needs full parallel access
#pragma HLS ARRAY_PARTITION variable=localA complete dim=2
#pragma HLS ARRAY_PARTITION variable=localB complete dim=1

    // Load A
    for (int i = 0; i < MAX_SIZE; i++) {
        for (int j = 0; j < MAX_SIZE; j++) {
#pragma HLS PIPELINE II=1
            localA[i][j] = A_mem[addr(i, j)];
        }
    }

    // Load B
    for (int i = 0; i < MAX_SIZE; i++) {
        for (int j = 0; j < MAX_SIZE; j++) {
#pragma HLS PIPELINE II=1
            localB[i][j] = B_mem[addr(i, j)];
        }
    }

    // Compute: j is the "time" dimension (sequential),
    // i is pipelined, k (the reduction/stationary-operand dim) is unrolled
    for (int j = 0; j < MAX_SIZE; j++) {
        for (int i = 0; i < MAX_SIZE; i++) {
#pragma HLS PIPELINE II=1
            acc_t sum = 0;
            for (int k = 0; k < MAX_SIZE; k++) {
#pragma HLS UNROLL
                sum += (acc_t)localA[i][k] * (acc_t)localB[k][j];
            }
            localC[i][j] = sum;
        }
    }

    // Store C
    for (int i = 0; i < MAX_SIZE; i++) {
        for (int j = 0; j < MAX_SIZE; j++) {
#pragma HLS PIPELINE II=1
            C_mem[addr(i, j)] = localC[i][j];
        }
    }
}