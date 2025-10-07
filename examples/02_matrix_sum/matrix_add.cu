#include <stdio.h>
#include <stdlib.h>
#include "vector.h"

void matrix_add(int **A, int **B, int **C, int size) {
    for (int i = 0; i < size; ++i) {
        for (int j = 0; j < size; ++j) {
            C[i][j] = A[i][j] + B[i][j];
        }
    }
}

void print_matrix(int **A, int size) {
    for (int i = 0; i < size; ++i) {
        for (int j = 0; j < size; ++j) {
            printf("%d ", A[i][j]);
        }
        printf("\n");
    }
}

int** malloc_matrix(int size) {
    int **M = malloc(sizeof(int*) * size);
    for (int i = 0; i < size; ++i) {
        M[i] = malloc(sizeof(int) * size);
    }

    return M;
}

void free_matrix(int **M, int size) {
    for (int i = 0; i < size; ++i) {
        free(M[i]);
    }
    free(M);
}

int** Vector_to_matrix(Vector_t *v, int m_size) {
    int **matrix = malloc_matrix(m_size);
    int v_index = 0;
    for (int i = 0; i < m_size; ++i) {
        for (int j = 0; j < m_size; ++j) {
            matrix[i][j] = v->arr[v_index % v->size];
            v_index++;
        }
    }
    return matrix;
}

int main() {
    Vector_t *v = arr_to_Vector((int[]){11, 22}, 2);
    print_Vector(v, "\n");

    int **M = Vector_to_matrix(v, 5);
    print_matrix(M, 5);

    free_Vector(v);
}
