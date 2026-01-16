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
#include <stdbool.h>
#define SIZE 1000

/*
 * @brief Test code to see if the code produced by the parallel OpenMP + MPI alogirtm is correct 
 * compared to the sequential algorithm.  This test only covers the case of matrices of 
 * size 1000x1000, but during the development phase other combinations were also tested.
 * The program expects that the files containing the matrices are already present. 
 * Reads the L matrices of both versions and performs an element-by-element difference. 
 * If the two elements are not the same then the test is considered failed. Otherwise it is 
 * considered passed. 
 * The same procedure is applied to the U matrices. If both tests are passed then the overall 
 * test is passed, if there is even one unexpected value then the test is failed.
 */
int main(int argc, char* argv[]){

	printf("Reading Matrix L...Sequential vs Parallel OMP-MPI\n");
	FILE *sequentialL = fopen("./results/sequential/sequentialLMatrix1000.bin", "rb");
    FILE *parallelL = fopen("./results/parallelOMP-MPI/parallelLMatrix1000x2Threadsx2Processes.bin", "rb");
    
    if (sequentialL == NULL || parallelL == NULL) {
        perror("Errore nell'apertura dei file binari delle matrici L");
        return EXIT_FAILURE;
    }
    double* sequential_elementL = (double*) malloc(SIZE*SIZE*sizeof(double));
    double* parallel_elementL = (double*) malloc(SIZE*SIZE*sizeof(double));
    bool test1_passed = true;
    bool test2_passed = true;
	
	for(int i=0; i<SIZE; i++){
		for(int j=0; j<SIZE; j++){
			if(!(fread(&sequential_elementL[i*SIZE+j], sizeof(double), 1, sequentialL)==1))
				fclose(sequentialL);
		}
	}
	
	for(int i=0; i<SIZE; i++){
		for(int j=0; j<SIZE; j++){
			if(!(fread(&parallel_elementL[i*SIZE+j], sizeof(double), 1, parallelL)==1))
				fclose(parallelL);
		}
	}
			
	fclose(sequentialL);
	fclose(parallelL);

	for(int i=0; i<SIZE; i++){
		for(int j=0; j<SIZE; j++){
			if(sequential_elementL[i*SIZE+j] != parallel_elementL[i*SIZE+j])
				test1_passed=false;
		}
	}
	
	free(sequential_elementL);
	free(parallel_elementL);

	FILE *sequentialU = fopen("./results/sequential/sequentialUMatrix1000.bin", "rb");
    FILE *parallelU = fopen("./results/parallelOMP-MPI/parallelUMatrix1000x2Threadsx2Processes.bin", "rb");
    
    if (sequentialU == NULL || parallelU == NULL) {
        perror("Errore nell'apertura dei file binari delle matrici U");
        return EXIT_FAILURE;
    }
    double* sequential_elementU = (double*) malloc(SIZE*SIZE*sizeof(double));
    double* parallel_elementU = (double*) malloc(SIZE*SIZE*sizeof(double));
	
	printf("Reading Matrix U...Sequential vs Parallel OMP-MPI\n");
	for(int i=0; i<SIZE; i++){
		for(int j=0; j<SIZE; j++){
			if(!(fread(&sequential_elementU[i*SIZE+j], sizeof(double), 1, sequentialU)==1))
				fclose(sequentialU);
		}
	}
	
	for(int i=0; i<SIZE; i++){
		for(int j=0; j<SIZE; j++){
			if(!(fread(&parallel_elementU[i*SIZE+j], sizeof(double), 1, parallelU)==1))
				fclose(parallelU);
		}
	}
			
	fclose(sequentialU);
	fclose(parallelU);
	
	//faccio i confronti
	for(int i=0; i<SIZE; i++){
		for(int j=0; j<SIZE; j++){
			if(sequential_elementU[i*SIZE+j] != parallel_elementU[i*SIZE+j])
				test2_passed=false;
		}
	}
	
	free(sequential_elementU);
	free(parallel_elementU);

	if(test1_passed && test2_passed)
		printf("Test Passed :)\n");
	else
		printf("Test Failed :(\n");

	return 0;  
}
