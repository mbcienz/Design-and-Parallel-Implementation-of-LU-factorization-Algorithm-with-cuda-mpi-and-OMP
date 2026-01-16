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
//include to the matrix utils. This file contains some useful basics matrix functions
#include "../headers/MatrixUtils.h"

/*
 * @brief This funcition perform the LU factorization using gaussian elimination without pivoting.
 * The matrices are represented with the vector form. The function iterates n-1 rows of the 
 * matrix u. For each row k, it calculates the multiplier (u[i * size + k] / u[k * size + k]) 
 * and inserts it at position l[i * size + k]. It then updates all columns of u subsequent to column k
 * @param l Pointer to the L matrix
 * @param u Pointer to the mat matrix, input matrix
 * @param size size of the matrix, since lu needs square matrixes, needs to know only one dimension.
 */
void decompose(double* l, double* u, int size){

    for (int k = 0; k < size - 1; k++) {

        for (int i = k + 1; i < size; i++) {
            double factor = u[i * size + k] / u[k * size + k];
            l[i * size + k] = factor;

            for (int j = k; j < size; j++) {
                u[i * size + j] -= factor * u[k * size + j];
            }
        }
    }
}


/*
 * @brief Main function. it takes two command-line parameters as input. 
 * The first parameter indicates the size of the matrix. Since it is square, only one parameter
 * is needed. The second indicates the mode of execution. If set to "none" then it saves the 
 * execution times of the decompose function into a dedicated file. If set to "test" then it 
 * saves in two binary files the matrices U and L resulting from the decomposition.
 * It takes care of allocating and initializing the matrices mat and L. It measures the 
 * execution time of the decomposition function. When it is finished, depending on the 
 * execution mode chosen, it either saves the time measurements taken or writes the two 
 * matrices resulting from the decomposition to a binary file. 
 * Finally, it deallocates the initially allocated matrices.
 *
 */
int main(int argc, char* argv[])
{
    if(argc != 3) {
    	printf("Matrix Size missing in the arguments \n");
    	return -1;
    }
    clock_t begin_program, end_program;

    begin_program = clock();
    
    int size = strtol(argv[1],(char **)NULL,10);
	char *mode = argv[2];

	double* mat;
	double* l;

	mat = generateMatrix(size);
	l = generateMatrix(size);
	initializeMatrix(mat, size);
	LUinitialization(l, size);

	clock_t begin, end;

	begin = clock();
	decompose(l, mat, size);
	end = clock();
	
	end_program = clock();

	if(strcmp(mode, "none") == 0){
		FILE *fp;
    	fp = fopen("./measurements/sequentialMeasurements.txt","a+");
    	fprintf(fp,"%d ", size);
  		fprintf(fp,"%f ", (double)(end - begin) / CLOCKS_PER_SEC);
  		fprintf(fp,"%f\n", (double)(end_program - begin_program) / CLOCKS_PER_SEC);
  		fclose(fp);
	}
	
	if(strcmp(mode, "test") == 0){
		char filename[100];
	    sprintf(filename, "./results/sequential/sequentialUMatrix%d.bin", size);
	    saveMatrixToFile(filename, mat, size);
	    sprintf(filename, "./results/sequential/sequentialLMatrix%d.bin", size);
	    saveMatrixToFile(filename, l, size);
	}

	deallocateMatrix(l);
	deallocateMatrix(mat);

  	return 0;
}