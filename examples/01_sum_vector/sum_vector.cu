#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#define ARR_SIZE 1000

__global__ void sum_arr_kernel(int *arr1, int *arr2, int *arr3, int size) {
	int index = blockIdx.x * blockDim.x + threadIdx.x;
	if(index < size) arr3[index] = arr1[index] + arr2[index];
}

__host__ void sum_arr_parallel(int *h_arr1, int *h_arr2, int *h_arr3, int size) {
	int *d_arr1, *d_arr2, *d_arr3;

	cudaError_t err;
	err = cudaMalloc((void**) &d_arr1, ARR_SIZE * sizeof(int));
	if(err != cudaSuccess) {
		printf("cuda error!\n");
		printf("1st cudaMalloc\n");
		exit(EXIT_FAILURE);
	}

	err = cudaMalloc((void**) &d_arr2, ARR_SIZE * sizeof(int));
	if(err != cudaSuccess) {
		printf("cuda error!\n");
		printf("2st cudaMalloc\n");
		exit(EXIT_FAILURE);
	}

	err = cudaMalloc((void**) &d_arr3, ARR_SIZE * sizeof(int));
	if(err != cudaSuccess) {
		printf("cuda error!\n");
		printf("3st cudaMalloc\n");
		exit(EXIT_FAILURE);
	}

	err = cudaMemcpy(d_arr1, h_arr1, ARR_SIZE * sizeof(int), cudaMemcpyHostToDevice);
	if(err != cudaSuccess) {
		printf("cuda error!\n");
		printf("1st cudaMemcpy\n");
		exit(EXIT_FAILURE);
	}

	err = cudaMemcpy(d_arr2, h_arr2, ARR_SIZE * sizeof(int), cudaMemcpyHostToDevice);
	if(err != cudaSuccess) {
		printf("cuda error!\n");
		printf("2st cudaMemcpy\n");
		exit(EXIT_FAILURE);
	}

	sum_arr_kernel<<<ceil(size / 256.0), 256>>>(d_arr1, d_arr2, d_arr3, size);

	err = cudaMemcpy(h_arr3, d_arr3, ARR_SIZE * sizeof(int), cudaMemcpyDeviceToHost);
	if(err != cudaSuccess) {
		printf("cuda error!\n");
		printf("3st cudaMemcpy\n");
		exit(EXIT_FAILURE);
	}

	cudaFree(d_arr1);
	cudaFree(d_arr2);
	cudaFree(d_arr3);
}

__host__ void print_arr(int *arr, int size, const char *end) {
	printf("[");
	for(int i = 0; i < size; ++i) {
		printf("%d", arr[i]);
		if(i < (size - 1)) printf(", ");
	}
	printf("]%s", end);
}

int main() {
	int *h_arr1, *h_arr2, *h_arr3;
	
	h_arr1 = (int*) malloc(ARR_SIZE * sizeof(int));
	h_arr2 = (int*) malloc(ARR_SIZE * sizeof(int));
	h_arr3 = (int*) malloc(ARR_SIZE * sizeof(int));

	for(int i = 0; i < ARR_SIZE; ++i) {
		h_arr1[i] = i;
		h_arr2[i] = i * 2;
	}

	printf("a = ");
	print_arr(h_arr1, ARR_SIZE, "\n");
	printf("b = ");
	print_arr(h_arr2, ARR_SIZE, "\n");

	sum_arr_parallel(h_arr1, h_arr2, h_arr3, ARR_SIZE);

	printf("c = ");
	print_arr(h_arr3, ARR_SIZE, "\n");

	free(h_arr1);
	free(h_arr2);
	free(h_arr3);

	return EXIT_SUCCESS;
}

