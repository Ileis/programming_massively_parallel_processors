#include <stdlib.h>
#include <stdio.h>
#include "vector.h"

Vector_t* Vector() {
    Vector_t *v = malloc(sizeof(Vector_t));
    v->arr = NULL;
    v->size = 0;
    v->len = 0;
    return v;
}

Vector_t* arr_to_Vector(int *arr, int size) {
    Vector_t *v = malloc(sizeof(Vector_t));
    v->arr = malloc(sizeof(int) * size);
    v->size = size;
    v->len = size;
    for (int i = 0; i < size; ++i) {
        v->arr[i] = arr[i];
    }
    return v;
}

void print_Vector(Vector_t *v, const char *end) {
    printf("size: %d\nlen: %d\n", v->size, v->len);
    printf("[");
    for (int i = 0; i < v->size; ++i) {
        printf("%d", v->arr[i]);
        if (i < (v->size - 1)) printf(", ");
    }
    printf("]%s", end);
}

void free_Vector(Vector_t *v) {
    free(v->arr);
    free(v);
}

static int resize_Vector(Vector_t *v) {
    if (v->len == 0) {
        v->len = 1;
    } else {
        v->len *= 2;
    }
    int *old_arr = v->arr;
    v->arr = malloc(sizeof(int) * v->len);
    for(int i = 0; i < v->size; ++i) {
        v->arr[i] = old_arr[i];
    }
    free(old_arr);
    return v->len;
}

int append_Vector(Vector_t *v, int element) {
    if(v->size == v->len) {
        resize_Vector(v);
    }
    v->arr[v->size++] = element;
    return v->size;
}

int remove_Vector(Vector_t *v, int index) {
    if (index >= v->size || index < 0)
        return -1;
    for (int i = index + 1; i < v->size; ++i) {
        v->arr[i - 1] = v->arr[i];
    }
    return --v->size;
}

