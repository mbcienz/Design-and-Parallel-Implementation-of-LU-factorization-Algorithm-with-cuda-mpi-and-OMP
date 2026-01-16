.PHONY: all prova compile0 compile1 compile2 compile3 execute compiletests test clean

all: clean compile0 execute clean compile1 execute clean compile2 execute clean compile3 execute clean

compile0:
		@echo "----------------------Compiling with optimization O0----------------------"
		@gcc -O0 -Wall -c ./source/lu.c -o ./build/lu.o
		@gcc -O0 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtils.o
		@gcc -o ./build/luSequential ./build/lu.o ./build/MatrixUtils.o
		@mpicc -O0 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtilsMPI.o
		@mpicc -O0 -Wall -c ./source/luParallelMPI-OMP.c -o ./build/luParallelMPI-OMP.o -fopenmp
		@mpicc -o ./build/luParallelMPI-OMP ./build/luParallelMPI-OMP.o ./build/MatrixUtilsMPI.o -fopenmp
		@nvcc -O0 -c ./source/MatrixUtilsCuda.cu -o ./build/MatrixUtilsCuda.o
		@nvcc -O0 -c ./source/lucuda.cu -o ./build/lucuda.o
		@nvcc -o ./build/luParallelCUDA ./build/MatrixUtilsCuda.o ./build/lucuda.o 

compile1:
		@echo "----------------------Compiling with optimization O1----------------------"
		@gcc -O1 -Wall -c ./source/lu.c -o ./build/lu.o
		@gcc -O1 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtils.o
		@gcc -o ./build/luSequential ./build/lu.o ./build/MatrixUtils.o
		@mpicc -O1 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtilsMPI.o
		@mpicc -O1 -Wall -c ./source/luParallelMPI-OMP.c -o ./build/luParallelMPI-OMP.o -fopenmp
		@mpicc -o ./build/luParallelMPI-OMP ./build/luParallelMPI-OMP.o ./build/MatrixUtilsMPI.o -fopenmp
		@nvcc -O1 -c ./source/MatrixUtilsCuda.cu -o ./build/MatrixUtilsCuda.o
		@nvcc -O1 -c ./source/lucuda.cu -o ./build/lucuda.o
		@nvcc -o ./build/luParallelCUDA ./build/MatrixUtilsCuda.o ./build/lucuda.o 

compile2:
		@echo "----------------------Compiling with optimization O2----------------------"
		@gcc -O2 -Wall -c ./source/lu.c -o ./build/lu.o
		@gcc -O2 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtils.o
		@gcc -o ./build/luSequential ./build/lu.o ./build/MatrixUtils.o
		@mpicc -O2 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtilsMPI.o
		@mpicc -O2 -Wall -c ./source/luParallelMPI-OMP.c -o ./build/luParallelMPI-OMP.o -fopenmp
		@mpicc -o ./build/luParallelMPI-OMP ./build/luParallelMPI-OMP.o ./build/MatrixUtilsMPI.o -fopenmp
		@nvcc -O2 -c ./source/MatrixUtilsCuda.cu -o ./build/MatrixUtilsCuda.o
		@nvcc -O2 -c ./source/lucuda.cu -o ./build/lucuda.o
		@nvcc -o ./build/luParallelCUDA ./build/MatrixUtilsCuda.o ./build/lucuda.o 

compile3:
		@echo "----------------------Compiling with optimization O3----------------------"
		@gcc -O3 -Wall -c ./source/lu.c -o ./build/lu.o
		@gcc -O3 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtils.o
		@gcc -o ./build/luSequential ./build/lu.o ./build/MatrixUtils.o
		@mpicc -O3 -Wall -c ./source/MatrixUtils.c -o ./build/MatrixUtilsMPI.o
		@mpicc -O3 -Wall -c ./source/luParallelMPI-OMP.c -o ./build/luParallelMPI-OMP.o -fopenmp
		@mpicc -o ./build/luParallelMPI-OMP ./build/luParallelMPI-OMP.o ./build/MatrixUtilsMPI.o -fopenmp
		@nvcc -O3 -c ./source/MatrixUtilsCuda.cu -o ./build/MatrixUtilsCuda.o
		@nvcc -O3 -c ./source/lucuda.cu -o ./build/lucuda.o
		@nvcc -o ./build/luParallelCUDA ./build/MatrixUtilsCuda.o ./build/lucuda.o 

execute:
		@echo "----------------------------Execution---------------------------"
		@for size in 1000 2000 5000 10000; do	\
			echo "Running sequential version with size $$size";	\
			./build/luSequential $$size none;	\
			echo "Running cuda version with size $$size";	\
			./build/luParallelCUDA $$size none;	\
			for processor in 1 2 4 8; do	\
				for threads in 1 2 4 8; do	\
				echo "Running MPI-OMP version with size $$size, $$processor processor/s and $$threads thread/s";	\
				mpiexec -n $$processor ./build/luParallelMPI-OMP $$threads $$size none;	\
				done	\
			done	\
    	done

compiletests:
		@gcc -O2 -Wall -c ./testCase/sequential-OMPMPI1000.c -o ./build/testCase1.o
		@gcc -o ./build/testCase1 ./build/testCase1.o
		@nvcc -O2 -c ./testCase/sequential-CUDA1000.cu -o ./build/testCase2.o
		@nvcc -o ./build/testCase2 ./build/testCase2.o


test: clean compile2 compiletests
		@echo "----------------------Starting Tests----------------------"
		@echo "--------------TestCase1 sequential vs OMP-MPI-------------"
		./build/luSequential 1000 test
		mpiexec -n 2 ./build/luParallelMPI-OMP 2 1000 test
		./build/testCase1
		@echo "---------------TestCase2 sequential vs CUDA---------------"
		./build/luParallelCUDA 1000 test
		./build/testCase2
		@echo "------------------------End Tests-------------------------"

test2:
		@echo "----------------------Starting Tests----------------------"
		@echo "--------------TestCase1 sequential vs OMP-MPI-------------"
		./build/luSequential 1000 test
		mpiexec -n 2 ./build/luParallelMPI-OMP 2 1000 test
		./build/testCase1
		@echo "---------------TestCase2 sequential vs CUDA---------------"
		./build/luParallelCUDA 1000 test
		./build/testCase2
		@echo "------------------------End Tests-------------------------"


clean:
		@rm -rf ./build/*
		@rm -rf ./results/sequential/*
		@rm -rf ./results/parallelOMP-MPI/*
		@rm -rf ./results/parallelOMP-CUDA/*