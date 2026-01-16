/*
Course: High Performance Computing 2023/2024

Lecturer: 	Moscato Francesco 	fmoscato@unisa.it

Student: Vincenzo Capaldo 	0622702347 	v.capaldo7@studenti.unisa.it
Copyright (C) 2024 

	This file is part of HPCWorkProject.

    HPCWorkProject is free software: you can redistribute it and/or modify it 
	under the terms of the GNU General Public License as published by 
	the Free Software Foundation, either version 3 of the License, or 
	(at your option) any later version.

    HPCWorkProject is distributed in the hope that it will be useful, 
	but WITHOUT ANY WARRANTY; without even the implied warranty of 
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU 
	General Public License for more details.

    You should have received a copy of the GNU General Public License 
	along with Foobar. If not, see <https://www.gnu.org/licenses/>. 

*/
/*
					REQUIREMENTS OF THE ASSIGNMENT 
 provide a parallel version of LU factorization algorithm with both "OpenMP + MPI" 
 and "OpenMP + Cuda" approaches, comparing results with a known solution 
 on single-processing node. Results and differences shall be discussed 
 for different inputs (type and size). The parallel algorithm used in "
 OpenMP + MPI" solution could not be the same of the "OpenMP + CUDA" approach.
*/


#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "../headers/MatrixUtils.h"
#include <cuda.h>
#include <cuda_runtime.h>

#define TILE_WIDTH 16


/*
 * Macro used to check cuda function errors.
 */
#define CUDA_CHECK(X){\
    cudaError_t _m_cudaStat = X;\
    if(cudaSuccess!=_m_cudaStat){\
        fprintf(stderr, "\nCUDA_ERROR: %s in file %s line %d\n", cudaGetErrorString(_m_cudaStat), __FILE__, __LINE__);\
        exit(1);\
    } }

/*
 * @brief First Kernel. Threads that fall under the condition (row > iteration && col == iteration) perform 
 * the calculation and writing of the multiplier
 * @param l pointer to the L matrix allocated on the device memory
 * @param u pointer to the U matrix allocated on the device memory
 * @param size is the size od the square matrxes
 * @param iteration is the current row of the iteration  
 */
__global__ void computeL(double* l, double* u, int size, int iteration) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
        if(row>=size || col>=size)
            return;

        if (row > iteration && col == iteration) {
            l[row*size+col] = u[row*size+col] / u[col*size+col];
        }
}

/*
 * @brief Second Kernel. Threads that fall under the condition (col >= iteration && row > iteration) updates 
 * the cells that meet the condition, using the multiplier calculated by the first kernel
 * @param l pointer to the L matrix allocated on the device memory
 * @param u pointer to the U matrix allocated on the device memory
 * @param size is the size od the square matrxes
 * @param iteration is the current row of the iteration  
 */
__global__ void computeU(double* l, double* u, int size, int iteration) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
        if(row>=size || col>=size)
            return;
        
        if (col >= iteration && row > iteration) {
            u[row*size+col] -= l[row*size+iteration] * u[iteration*size+col];
        }
}

/*
 * @brief Main function. it takes two command-line parameters as input. 
 * The first parameter indicates the size of the matrix. Since it is square, only one parameter
 * is needed. The second indicates the mode of execution. If set to "none" then it saves the 
 * execution times of the decompose function into a dedicated file. If set to "test" then it 
 * saves in two binary files the U and L matrices resulting from the decomposition.
 * It takes care of allocating and initializing the matrices mat and L on the host and 
 * allocate and copy those in the matrices mat_device and l_device on the device. 
 * Then tt measures the execution time of the decomposition function which is given by
 * size - 1 sequential calls of the sequence kernel1 - kernel2. After the for loop it while 
 * copy the results matrixes fron the device to the host. When it is finished, depending on the 
 * execution mode chosen, it either saves the time measurements taken or writes the two 
 * matrices resulting from the decomposition to a binary file. 
 * Finally, it deallocates the initially allocated matrices on both host and device memory.
 *
 */
int main(int argc, char* argv[])
{
    if(argc != 3) {
    	printf("Too few arguments : matrix_size mode \n");
    	return -1;
    }
    int size = strtol(argv[1],(char **)NULL,10);
    char *mode = argv[2];

    clock_t start_program, end_program;
    start_program = clock(); 

    double* mat;
	double* l;

	mat = generateMatrix(size);
	l = generateMatrix(size);
	initializeMatrix(mat, size);
	LUinitialization(l, size);

	double* mat_device; 
	double* l_device;

    CUDA_CHECK(cudaMalloc((void**)&mat_device, size*size*sizeof(double)));
    CUDA_CHECK(cudaMalloc((void**)&l_device, size*size*sizeof(double)));
    CUDA_CHECK(cudaMemcpy(mat_device, mat, size*size*sizeof(double), cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(l_device, l, size*size*sizeof(double), cudaMemcpyHostToDevice));

	int gridSize = size/TILE_WIDTH;
	if(gridSize*TILE_WIDTH<size)
		gridSize=gridSize+1;

	dim3 threadBlock(TILE_WIDTH, TILE_WIDTH);
	dim3 grid(gridSize, gridSize);	

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cudaEventRecord(start, 0);

	for(int i=0; i<size-1; i++){
        computeL<<<grid,threadBlock>>>(l_device, mat_device, size, i);
        CUDA_CHECK(cudaGetLastError());
        cudaDeviceSynchronize(); 

        computeU<<<grid,threadBlock>>>(l_device, mat_device, size, i);
        CUDA_CHECK(cudaGetLastError());
        cudaDeviceSynchronize();
    }

	cudaEventRecord(stop, 0);
    cudaEventSynchronize(stop);

    float elapsed;
    cudaEventElapsedTime(&elapsed, start, stop);
    elapsed = elapsed/1000.f; // convert to seconds
    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    CUDA_CHECK(cudaMemcpy(mat, mat_device, size*size*sizeof(double), cudaMemcpyDeviceToHost));
    CUDA_CHECK(cudaMemcpy(l, l_device, size*size*sizeof(double), cudaMemcpyDeviceToHost));
    
	end_program = clock();

    if(strcmp(mode, "none") == 0){
        FILE *fp;
        fp = fopen("./measurements/parallelOMP-CUDAMeasurements.txt","a+");
        fprintf(fp,"%d ", size);
        fprintf(fp,"%f ", elapsed);
        fprintf(fp,"%f\n", (double)(end_program - start_program) / CLOCKS_PER_SEC);
        fclose(fp);
    }
    
    if(strcmp(mode, "test") == 0){
        char filename[100];
        sprintf(filename, "./results/parallelOMP-CUDA/parallelUMatrix%d.bin", size);
        saveMatrixToFile(filename, mat, size);
        sprintf(filename, "./results/parallelOMP-CUDA/parallelLMatrix%d.bin", size);
        saveMatrixToFile(filename, l, size);
    }
    
    cudaFree(mat_device);
    cudaFree(l_device);
	deallocateMatrix(l);
	deallocateMatrix(mat);
    
  	return 0;
}