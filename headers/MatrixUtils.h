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

#ifndef MATRIXUTILS_H
#define MATRIXUTILS_H

/*
 *  @brief It allocates a matrix (in the vectorial form) of size size * size of double type and return a pointer to that matrix.  
 *	@param size is the size of the sqare matrix
 */
double* generateMatrix(int size);

/*
 *  @brief It initialize a matrix of size size * size of double type. It is used to inizialized the input matrix  
 * @param mat is the pointer to the matrix
 * @param size is the size of the square matrix
 */
void initializeMatrix(double* mat, int size);

/*
 * @brief Deallocate the given matrix
 * @param mat pointer to the matrix to deallocate
 */
void deallocateMatrix(double* mat);

/*
 * @brief Print on standard output, the given matrix of size size*size 
 * @param mat pointer to the matrix to print
 * @param size size of the square matrix 
 */
void printMatrix(double* mat, int size);

/*
 *  @brief saves the matrix of size size * size of double type, passed by parameter to a binary file 
 * (which name is given from the caller) in the results folder
 * @param filename path/name.bin of the file which will contains the matrix matrix
 * @param matrix pointer to the matrix to save
 * @param size size of the square matrix
 */
void saveMatrixToFile(const char *filename, double* matrix, int size);

/*
 *  @brief It initialize the L matrix of size size * size of double type. It has 1 on the main diagonal end 0 in 
 * all others cells.
 * @param l pointer to the L matrix
 * @param size size of the square matrix
 */
void LUinitialization(double* l, int size);
#endif