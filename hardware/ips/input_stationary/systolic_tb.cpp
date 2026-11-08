#include <iostream>
#include <cstdlib>
#include <ctime>
#include "systolic_params.h"

// DUT prototype
void IS_64x64(
    data_t A_mem[NUM_ELEMS],
    data_t B_mem[NUM_ELEMS],
    acc_t  C_mem[NUM_ELEMS]
);

int main() {
    static data_t A_mem[NUM_ELEMS];
    static data_t B_mem[NUM_ELEMS];
    static acc_t  C_mem[NUM_ELEMS];
    static acc_t  C_ref[NUM_ELEMS];

    srand(42);

    // -------------------------------------------------
    // Random stimulus generation
    // -------------------------------------------------
    for (int i = 0; i < NUM_ELEMS; i++) {
        A_mem[i] = (data_t)((rand() % 17) - 8);   // range [-8, 8]
        B_mem[i] = (data_t)((rand() % 17) - 8);
    }

    // -------------------------------------------------
    // Software golden reference (row-major, C = A * B)
    // -------------------------------------------------
    for (int i = 0; i < MAX_SIZE; i++) {
        for (int j = 0; j < MAX_SIZE; j++) {
            acc_t sum = 0;
            for (int k = 0; k < MAX_SIZE; k++) {
                sum += (acc_t)A_mem[addr(i, k)] * (acc_t)B_mem[addr(k, j)];
            }
            C_ref[addr(i, j)] = sum;
        }
    }

    // -------------------------------------------------
    // Call DUT
    // -------------------------------------------------
    IS_64x64(A_mem, B_mem, C_mem);

    // -------------------------------------------------
    // Compare results
    // -------------------------------------------------
    int errors = 0;
    for (int i = 0; i < MAX_SIZE; i++) {
        for (int j = 0; j < MAX_SIZE; j++) {
            int idx = addr(i, j);
            if (C_mem[idx] != C_ref[idx]) {
                if (errors < 20) { // limit printed mismatches
                    std::cout << "MISMATCH at (" << i << "," << j << "): "
                              << "DUT=" << C_mem[idx].to_int()
                              << " REF=" << C_ref[idx].to_int() << std::endl;
                }
                errors++;
            }
        }
    }

    if (errors == 0) {
        std::cout << "TEST PASSED: 64x64 matrix multiply correct." << std::endl;
        return 0;
    } else {
        std::cout << "TEST FAILED: " << errors << " mismatches out of "
                   << NUM_ELEMS << " elements." << std::endl;
        return 1;
    }
}
