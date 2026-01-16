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
#include <cuda.h>
#include "../headers/MatrixUtils.h"

/*
 *  @brief It allocates a matrix (in the vectorial form) of size size * size of double type and return a pointer to that matrix.  
 *  @param size is the size of the sqare matrix
 */
double *generateMatrix(int size) {
    double *mat = (double *)malloc(size * size * sizeof(double));

    if (mat == NULL) {
        fprintf(stderr, "Memory Allocation Error\n");
        exit(EXIT_FAILURE);
    }

    return mat;
}

/*
 *  @brief It initialize a matrix of size size * size of double type. It is used to inizialized the input matrix  
 * @param mat is the pointer to the matrix
 * @param size is the size of the square matrix
 */
void initializeMatrix(double* mat, int size){
    for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
            if (i == j) {
                mat[i * size + j] = 2.0;  // main diagonal
            } else if (i < j) {
                mat[i * size + j] = 1.0;  // top part
            } else {
                mat[i * size + j] = -1.0;  // bottom part
            }
        }
    }
}

/*
 * @brief Deallocate the given matrix
 * @param mat pointer to the matrix to deallocate
 */
void deallocateMatrix(double* mat) {
    free(mat);
}

/*
 * @brief Print on standard output, the given matrix of size size*size
 * @param mat pointer to the matrix to print
 * @param size size of the square matrix 
 */
void printMatrix(double* mat, int size){
	printf("\n \n");

	int i = 0, j = 0;
    for (i = 0; i < size; i++) {
        for(j = 0; j < size; j++) {
            printf("|  %f  | ", mat[i*size + j]);
        }
        printf("\n");
    }
}

/*
 *  @brief saves the matrix of size size * size of double type, passed by parameter to a binary file 
 * (which name is given from the caller) in the results folder
 * @param filename path/name.bin of the file which will contains the matrix matrix
 * @param matrix pointer to the matrix to save
 * @param size size of the square matrix
 */
void saveMatrixToFile(const char *filename, double* matrix, int size) {
    FILE *file = fopen(filename, "wb");  // "wb" sta per write binary

    if (file == NULL) {
        fprintf(stderr, "Impossibile aprire il file %s per la scrittura.\n", filename);
        exit(EXIT_FAILURE);
    }

    for(int i=0; i<size; i++){
        for(int j=0; j<size; j++){
            if(!(fwrite(&matrix[i*size+j], sizeof(double), 1, file)==1))
                fclose(file);
        }
	}

    fclose(file);
}

/*
 *  @brief It initialize the L matrix of size size * size of double type. It has 1 on the main diagonal end 0 in 
 * all others cells.
 * @param l pointer to the L matrix
 * @param size size of the square matrix
 */
void LUinitialization(double* l, int size){
    for (int i = 0; i < size; i++) {
        for (int j = 0; j < size; j++) {
            if (i == j) {
                l[i * size + j] = 1.0;
            } else {
                l[i * size + j] = 0.0;
            }
        }
    }
}
