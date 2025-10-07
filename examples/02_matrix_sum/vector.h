#ifndef VECTOR_H
#define VECTOR_H

typedef struct{
        int *arr;
        int size;
        int len;
} Vector_t;

Vector_t* Vector();
Vector_t* arr_to_Vector(int *arr, int size);
void print_Vector(Vector_t *v, const char *end);
void free_Vector(Vector_t *v);
int append_Vector(Vector_t *v, int element);
int remove_Vector(Vector_t *v, int index);

#endif
