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
#include <mpi.h>
#include <omp.h>
#include <math.h>

/*
 * @brief This funcition perform the LU factorization using gaussian elimination without pivoting.
 * The matrices are represented with the vector form. 
 * Each rank will calculate the number of rows which it will need to compute, the start_row
 * and the end_row indexes. Then, each rank will allocate two step*size buffers to perform 
 * decompositions on its part of the matrixes. Rank 0, which has the initial matrix and the 
 * L matrix initialized, is responsible for dividing them and sending a piece to each rank.
 * Each rank starts a for loop that iterates from row 0 to size-1. the rank, whose index k 
 * falls between start_row and end_row takes care of making a copy of the k-th row and broadcasting 
 * it to all the other ranks. The other ranks know which rank the row came from and wait for 
 * the broadcast call.  At that point, each process independently performs the insertion 
 * of the multiplier within its own L submatrix and the update of its own rows in the U matrix.
 * At the end of the for loop, each rank sends its own portion of the updated U matrix and 
 * L matrix with the corrected results to rank 0. Rank 0 is in charge of collecting the data 
 * and putting it together. 
 * @param l Pointer to the L matrix
 * @param u Pointer to the mat matrix, input matrix
 * @param size size of the matrix, since lu needs square matrixes, needs to know only one dimension.
 * @param n_threads number of threads on each MPI processor
 * @param rank rank of each MPI process
 * @param com_sz number of MPI processors in the communicator
 */
void decompose(double *l, double *u, int size, int n_threads, int rank, int com_sz) {
	
	int step = size/com_sz;
	int start_row = rank * step; 
	int end_row = (rank+1) * step;
	
	double* rcv_buffer = (double*) malloc(step * size * sizeof(double));
	double* rcv_bufferL = (double*) malloc(step * size * sizeof(double));
	double* bcast_row = (double*)malloc(size*sizeof(double));

	MPI_Scatter(u, step*size, MPI_DOUBLE, rcv_buffer, step*size, MPI_DOUBLE, 0, MPI_COMM_WORLD);
	MPI_Scatter(l, step*size, MPI_DOUBLE, rcv_bufferL, step*size, MPI_DOUBLE, 0, MPI_COMM_WORLD);
	
 	int r = 0;
	for(int k=0; k<size-1;k++){
		if(k>=start_row && k<end_row){
			for(int j=0; j<size;j++){
				bcast_row[j] = rcv_buffer[(r*size) + j];
			}
			MPI_Bcast(bcast_row, size, MPI_DOUBLE, k/step, MPI_COMM_WORLD);
			r++;
			#pragma omp parallel for num_threads(n_threads) default(none) shared(rcv_buffer, rcv_bufferL, bcast_row, r, size, step, start_row, end_row, k) 
			for(int i=r; i<step; i++){
				double factor = rcv_buffer[i*size+k] / bcast_row[k];
				rcv_bufferL[i*size+k] = factor;
				for (int j = k; j < size; j++) {
					rcv_buffer[i*size+j] -= factor * bcast_row[j];
	            }
			}

		}
		
		if(k<start_row){
			MPI_Bcast(bcast_row, size, MPI_DOUBLE, k/step, MPI_COMM_WORLD);
			#pragma omp parallel for num_threads(n_threads) default(none) shared(rcv_buffer, rcv_bufferL, bcast_row, r, size, step, start_row, end_row, k) 
			for(int i=0; i<step; i++){
				double factor = rcv_buffer[i*size+k] / bcast_row[k];
				rcv_bufferL[i*size+k] = factor;
				
				for (int j = k; j < size; j++) {
					rcv_buffer[i*size+j] -= factor * bcast_row[j];
	            }
			}
		}
		if(k>=end_row)
			MPI_Bcast(bcast_row, size, MPI_DOUBLE, k/step, MPI_COMM_WORLD);
	}

	MPI_Gather(rcv_buffer, step*size, MPI_DOUBLE, u, step*size, MPI_DOUBLE, 0, MPI_COMM_WORLD);
	MPI_Gather(rcv_bufferL, step*size, MPI_DOUBLE, l, step*size, MPI_DOUBLE, 0, MPI_COMM_WORLD);
	
	MPI_Barrier(MPI_COMM_WORLD);
	
	free(rcv_buffer);
	free(rcv_bufferL);

}

/*
 * @brief Main function. it takes three command-line parameters as input. 
 * The first parameter indicates the size of the matrix. Since it is square, only one parameter
 * is needed. The second indicates the number of OpenMP threads per MPI process.
 * The third indicates the mode of execution. If set to "none" then it saves the 
 * execution times of the decompose function into a dedicated file. If set to "test" then it 
 * saves in two binary files the matrices U and L resulting from the decomposition.
 * Only rank 0 takes care of allocating and initializing mat and L matrices. Then, each MPI process 
 * will call the decomposition function. Upon return, only rank 0, which will have the complete 
 * results, depending on the execution mode, it will write either the execution times or the 
 * U and L matrices to the file.
 * In the end, everyone deallocates their resources
 */
int main(int argc, char* argv[])
{
    if(argc != 4) {
    	printf("Invalid number of parameters\n");
    	return -1;
    }
    clock_t begin_program, end_program;
    begin_program = clock();

    int com_sz, rank;
    MPI_Init(&argc, &argv);
    MPI_Comm_size(MPI_COMM_WORLD, &com_sz);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);

    int n_threads = strtol(argv[1],(char **) NULL, 10);
    int size = strtol(argv[2],( char **)NULL, 10);
    char *mode = argv[3];
    
	omp_set_num_threads(n_threads);
	
	double* mat = NULL;
	double* l = NULL;

	if(rank==0){
		mat = generateMatrix(size);
		l = generateMatrix(size);
		initializeMatrix(mat, size);
		LUinitialization(l, size);
	}

	clock_t begin, end;
	MPI_Barrier(MPI_COMM_WORLD);

	begin = clock();
	decompose(l, mat, size, n_threads, rank, com_sz);
	MPI_Barrier(MPI_COMM_WORLD);
	end = clock();
	
	end_program = clock();

	if(rank==0){
		if(strcmp(mode, "none") == 0){
			FILE *fp;
		    fp = fopen("./measurements/parallelOMP-MPIMeasurements.txt","a+");
			fprintf(fp,"%d ", com_sz);
			fprintf(fp,"%d ", n_threads);
			fprintf(fp,"%d ", size);
			fprintf(fp,"%f ", (double)(end - begin) / CLOCKS_PER_SEC);
			fprintf(fp,"%f\n", (double)(end_program - begin_program) / CLOCKS_PER_SEC);
			fclose(fp);
		}
		if(strcmp(mode, "test") == 0){
			char filename[120];
		    sprintf(filename, "./results/parallelOMP-MPI/parallelUMatrix%dx%dThreadsx%dProcesses.bin", size, n_threads, com_sz);
		    saveMatrixToFile(filename, mat, size);
		    sprintf(filename, "./results/parallelOMP-MPI/parallelLMatrix%dx%dThreadsx%dProcesses.bin", size, n_threads, com_sz);
		    saveMatrixToFile(filename, l, size);
		}   
	}
	
	MPI_Barrier(MPI_COMM_WORLD);
    deallocateMatrix(l);
	deallocateMatrix(mat);
	MPI_Finalize();
  	
	return 0;
}
