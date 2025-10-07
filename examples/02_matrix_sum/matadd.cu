#include <stdio.h>
#include <stdlib.h>
#include <math.h>

// soma por elemento
__global__ void kernel_mat_add_01(float *d_c, float *d_a, float *d_b, int size) {
	int i = blockIdx.x * blockDim.x + threadIdx.x;
	int j = blockIdx.y * blockDim.y + threadIdx.y;
	if(i < size && j < size) d_c[i * size + j] = d_a[i * size + j] + d_b[i * size + j];
}

// soma por linha
__global__ void kernel_mat_add_02(float *d_c, float *d_a, float *d_b, int size) {
	int row = blockDim.y * blockIdx.y + threadIdx.y;
	if (row < size) {
		for (int i = 0; i < size; ++i) {
			d_c[row * size + i] = d_a[row * size + i] + d_b[row * size + i];
		}
	}
}

// soma por coluna
__global__ void kernel_mat_add_03(float *d_c, float *d_a, float *d_b, int size) {
	int col = blockDim.x * blockIdx.x + threadIdx.x;
	if (col < size) {
		for (int i = 0; i < size; ++i) {
			d_c[i * size + col] = d_a[i * size + col] + d_b[i * size + col];
		}
	}
}


void mat_add(float *h_c, float *h_a, float *h_b, int n) {
	int size = n * n * sizeof(float);
	float *d_a, *d_b, *d_c;

	cudaMalloc((void**)&d_a, size);
	cudaMalloc((void**)&d_b, size);
	cudaMalloc((void**)&d_c, size);

	cudaMemcpy(d_a, h_a, size, cudaMemcpyHostToDevice);
	cudaMemcpy(d_b, h_b, size, cudaMemcpyHostToDevice);
	
	float ratio = 16;
	// kernel<<<dimGrid, dimBlock>>>

	// dim3 dimGrid = dim3(ceil(n / ratio), ceil(n / ratio), 1);
	// dim3 dimBlock = dim3(ratio, ratio, 1);
	// kernel_mat_add_01<<<dimGrid, dimBlock>>>(d_c, d_a, d_b, n);

	// dim3 dimGrid = dim3(1, ceil(n / ratio), 1);
	// dim3 dimBlock = dim3(1, ratio, 1);
	// kernel_mat_add_02<<<dimGrid, dimBlock>>>(d_c, d_a, d_b, n);

	// dim3 dimGrid = dim3(ceil(n / ratio), 1, 1);
	// dim3 dimBlock = dim3(ratio, 1, 1);
	// kernel_mat_add_03<<<dimGrid, dimBlock>>>(d_c, d_a, d_b, n);

	cudaMemcpy(h_c, d_c, size, cudaMemcpyDeviceToHost);

	cudaFree(d_a);
	cudaFree(d_b);
	cudaFree(d_c);
}

void print_matrix(float *m, int size) {
	for(int i = 0; i < size * size; ++i) {
		printf("%f ", m[i]);
		if (i > 0 && (i + 1) % size == 0) printf("\n");
	}
}

int main(int argc, char **argv) {
	int size = atoi(argv[1]);
	float *h_a, *h_b, *h_c;
	h_a = (float*) malloc(sizeof(float) * size * size);
	h_b = (float*) malloc(sizeof(float) * size * size);
	h_c = (float*) malloc(sizeof(float) * size * size);


	for (int i = 0; i < size * size; ++i) {
		h_a[i] = 1;
		h_b[i] = 2;
	}
	print_matrix(h_a, size);
	printf("\n");
	print_matrix(h_b, size);
	printf("\n");

	mat_add(h_c, h_a, h_b, size);

	print_matrix(h_c, size);
	printf("\n");

	free(h_a);
	free(h_b);
	free(h_c);

	return EXIT_SUCCESS;
}
