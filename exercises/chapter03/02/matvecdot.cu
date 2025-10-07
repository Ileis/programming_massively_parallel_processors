#include <stdio.h>
#include <stdlib.h>
#include <math.h>

__global__ void kernel_matvecdot(float *d_A, float *d_B, float *d_C, int size) {
	int i = blockDim.y * blockIdx.y + threadIdx.y;
	if (i < size) {
		float acc = 0;
		for (int j = 0; j < size; ++j) acc += d_B[size * i + j] + d_C[j];
		d_A[i] = acc;
	}
}

void matvecdot(float *h_A, float *h_B, float *h_C, int size) {
	float *d_A, *d_B, *d_C;
	cudaMalloc((void**)&d_A, sizeof(float) * size);
	cudaMalloc((void**)&d_B, sizeof(float) * size * size);
	cudaMalloc((void**)&d_C, sizeof(float) * size);

	cudaMemcpy(d_B, h_B, sizeof(float) * size * size, cudaMemcpyHostToDevice);
	cudaMemcpy(d_C, h_C, sizeof(float) * size, cudaMemcpyHostToDevice);

	float block_width = 16;
	dim3 dim_grid = dim3(1, ceil(size / block_width), 1);
	dim3 dim_block = dim3(1, block_width, 1);
	kernel_matvecdot<<<dim_grid, dim_block>>>(d_A, d_B, d_C, size);

	cudaMemcpy(h_A, d_A, sizeof(float) * size, cudaMemcpyDeviceToHost);

	cudaFree(d_A);
	cudaFree(d_B);
	cudaFree(d_C);
}

void print_vec(float *vec, int size) {
	for (int i = 0; i < size; ++i) {
		printf("%9.3f", vec[i]);
		if (i < (size - 1)) printf(", ");
	}
}

void print_mat(float *mat, int size) {
	for (int i = 0; i < (size * size); ++i) {
		printf("%9.3f", mat[i]);
		if ((i % size) < (size - 1)) printf(", ");
		if ((i + 1) % size == 0) printf("\n");
	}
}

int main() {
	float *A, *B, *C;
	int size = 100;
	A = (float*) malloc(sizeof(float) * size);
	B = (float*) malloc(sizeof(float) * size * size);
	C = (float*) malloc(sizeof(float) * size);

	for (int i = 0; i < size; ++i) {
		for (int j = 0; j < size; ++j) {
			B[size * i + j] = i + 1;
		}
	}
	for (int i = 0; i < size; ++i) {
		C[i] = 3;
	}

	print_mat(B, size);
	printf("\n\n");
	print_vec(C, size);
	printf("\n\n");

	matvecdot(A, B, C, size);
	print_vec(A, size);
	printf("\n\n");

	free(A);
	free(B);
	free(C);

	return EXIT_SUCCESS;
}
