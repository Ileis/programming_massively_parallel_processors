#include <stdio.h>
#include <stdlib.h>
#include <time.h>

void check_cudaError(cudaError_t err) {
	if (err != cudaSuccess) {
		fprintf(stderr, "cuda error: %s", cudaGetErrorString(err));
		exit(1);
	}
}

__global__ void kernel_matrix_mult(double *d_A, double *d_B, double *d_C, int size) {
	int col = blockDim.x * blockIdx.x + threadIdx.x;
	int row = blockDim.y * blockIdx.y + threadIdx.y;
	if ((col < size) && (row < size)) {
		d_A[size * col + row] = 0;
		for (int i = 0; i < size; ++i) {
			d_A[size * col + row] += (d_B[size * col + i] * d_C[size * i + row]);
		}
	}
}

void matrix_mult_stub(double *h_A, double *h_B, double *h_C, int size) {
	double *d_A, *d_B, *d_C;
	check_cudaError(cudaMalloc((void**)&d_A, sizeof(double) * size * size));
	check_cudaError(cudaMalloc((void**)&d_B, sizeof(double) * size * size));
	check_cudaError(cudaMalloc((void**)&d_C, sizeof(double) * size * size));

	check_cudaError(cudaMemcpy(d_B, h_B, sizeof(double) * size * size, cudaMemcpyHostToDevice));
	check_cudaError(cudaMemcpy(d_C, h_C, sizeof(double) * size * size, cudaMemcpyHostToDevice));

	double block_width = 64;
	dim3 block_dim = dim3(ceil(size / block_width), ceil(size / block_width), 1);
	dim3 grid_dim = dim3(block_width, block_width, 1);
	kernel_matrix_mult<<<grid_dim, block_dim>>>(d_A, d_B, d_C, size);

	check_cudaError(cudaMemcpy(h_A, d_A, sizeof(double) * size * size, cudaMemcpyDeviceToHost));

	cudaFree(d_A);
	cudaFree(d_B);
	cudaFree(d_C);
}

void print_matrix(double *M, int size) {
	for (int i = 0; i < (size * size); ++i) {
		printf("%9.2f", M[i]);
		if ((i + 1) % size == 0) printf("\n");
		if ((i % size) < (size - 1)) printf(", ");
	}
}

int main(int argc, char **argv) {
	double *A, *B, *C;
	int size = atoi(argv[1]);


	A = (double*) malloc(sizeof(double) * size * size);
	B = (double*) malloc(sizeof(double) * size * size);
	C = (double*) malloc(sizeof(double) * size * size);

	for (int i = 0; i < size * size; ++i) {
		B[i] = rand() % 20;
		C[i] = rand() % 20;
	}
	print_matrix(B, size);
	printf("\n\n");
	print_matrix(C, size);
	printf("\n\n");

	clock_t t1 = clock();
	matrix_mult_stub(A, B, C, size);
	clock_t t2 = clock();

	print_matrix(A, size);
	printf("time: %f\n", ((double)(t2 - t1)) / CLOCKS_PER_SEC);

	free(A);
	free(B);
	free(C);

	return EXIT_SUCCESS;
}
