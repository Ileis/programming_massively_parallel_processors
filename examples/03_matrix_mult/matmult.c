#include <stdio.h>
#include <stdlib.h>
#include <time.h>

void matmult(float *A, float *B, float *C, int size) {
    for (int i = 0; i < size; ++i) {
        for (int j = 0; j < size; ++j) {
            A[size * i + j] = 0;
            for (int k = 0; k < size; ++k) {
                A[size * i + j] += (B[size * i + k] * C[size * k + j]);
            }
        }
    }
}

void print_matrix(float *M, int size) {
    for (int i = 0; i < (size * size); ++i) {
        printf("%9.2f", M[i]);
        if ((i + 1) % size == 0) printf("\n");
        if ((i % size) < (size - 1)) printf(", ");
    }
}

int main(int argc, char **argv) {
    float *A, *B, *C;
    int size = atoi(argv[1]);

    A = malloc(sizeof(float) * size * size);
    B = malloc(sizeof(float) * size * size);
    C = malloc(sizeof(float) * size * size);
    for (int i = 0; i < (size * size); ++i) {
        B[i] = rand() % 20;
        C[i] = rand() % 20;
    }

    print_matrix(B, size);
    printf("\n\n");
    print_matrix(C, size);
    printf("\n\n");

    	clock_t t1 = clock();
    matmult(A, B, C, size);
	clock_t t2 = clock();

    print_matrix(A, size);
    printf("time: %f\n", ((double)(t2 - t1)) / CLOCKS_PER_SEC);

    free(A);
    free(B);
    free(C);

    return EXIT_SUCCESS;
}
