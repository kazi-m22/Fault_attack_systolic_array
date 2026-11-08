#include "systolic_params.h"

void WS_64x64(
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

    // Only the dimension being unrolled (i) needs full parallel access
#pragma HLS ARRAY_PARTITION variable=localA complete dim=1
#pragma HLS ARRAY_PARTITION variable=localC complete dim=1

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

    // Initialize C
    for (int i = 0; i < MAX_SIZE; i++) {
        for (int j = 0; j < MAX_SIZE; j++) {
#pragma HLS PIPELINE II=1
            localC[i][j] = 0;
        }
    }

    // Compute: k is the "time" dimension (sequential, weight B[k][j] held stationary),
    // j is pipelined, i (streamed operand dim) is unrolled
    for (int k = 0; k < MAX_SIZE; k++) {
        for (int j = 0; j < MAX_SIZE; j++) {
#pragma HLS PIPELINE II=1
            for (int i = 0; i < MAX_SIZE; i++) {
#pragma HLS UNROLL
                localC[i][j] += (acc_t)localA[i][k] * (acc_t)localB[k][j];
            }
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