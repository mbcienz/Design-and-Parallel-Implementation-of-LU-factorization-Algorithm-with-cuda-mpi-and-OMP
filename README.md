# Design-and-Parallel-Implementation-of-LU-factorization-Algorithm-with-cuda-mpi-and-OMP

## Description
This project was developed as a university assignment for the **High Performance Computing** course and concerns the implementation and comparison of different versions of the **LU factorization** algorithm for a dense matrix.

Included are:
- a **sequential** version in C
- a **parallel CPU** version with **MPI + OpenMP**
- a **parallel GPU** version with **CUDA**

The objective is to analyze the performance, speedup, and scalability of the different solutions, as described in the attached report.

Theoretical references:
- LU decomposition: https://en.wikipedia.org/wiki/LU_decomposition
- High Performance Computing overview: https://en.wikipedia.org/wiki/High-performance_computing

---

## Project structure

```
HPCWorkProject/
├── source/            # Source code
│   ├── lu.c
│   ├── luParallelMPI-OMP.c
│   ├── lucuda.cu
│   ├── MatrixUtils.c
│   └── MatrixUtilsCuda.cu
├── headers/           # Header files
├── testCase/          # Test cases
├── results/           # Execution outputs
├── measurements/      # Measurements and R scripts
├── plots/             # Performance charts
├── makefile
└── ReportHighPerformanceComputing.pdf
```

---

## Requirements

To compile and run the project, the following are required:

- **GCC** with OpenMP support  
  https://gcc.gnu.org/
- **MPI** (e.g., OpenMPI)  
  https://www.open-mpi.org/
- **CUDA Toolkit** (for the GPU version)  
  https://developer.nvidia.com/cuda-toolkit
- **R** (optional, for generating charts)  
  https://www.r-project.org/

---

## Compilation

All versions can be compiled using the provided `makefile`.

```bash
make
```

The makefile handles:
- sequential version
- MPI + OpenMP version
- CUDA version

Makefile reference:
https://www.gnu.org/software/make/manual/make.html

---

## Execution

### Sequential version

```bash
./lu
```

### Parallel MPI + OpenMP version

```bash
mpirun -np <num_processes> ./luParallelMPI-OMP
```

MPI documentation:
https://www.mpi-forum.org/docs/

OpenMP documentation:
https://www.openmp.org/resources/openmp-specifications/

### CUDA version

```bash
./lucuda
```

CUDA programming guide:
https://docs.nvidia.com/cuda/cuda-c-programming-guide/

---

## Testing

The files in the `testCase/` folder allow verification of the correctness of the implementations with matrices of fixed size.

---

## Performance analysis

Performance measurements are available in the `measurements/` folder.
Charts were generated using **R** scripts and saved in `plots/`.

R language reference:
https://cran.r-project.org/manuals.html

---

## Report

The file **ReportHighPerformanceComputing.pdf** describes:
- theoretical approach
- implementation details
- hardware configuration
- results and speedup analysis

---

## License

The project is distributed under the **MIT** license (see `LICENSE` file).

MIT License:
https://opensource.org/licenses/MIT

---

## Author

University project developed for educational purposes.

