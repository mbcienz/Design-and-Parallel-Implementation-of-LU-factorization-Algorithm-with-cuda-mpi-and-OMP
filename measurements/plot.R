install.packages("ggplot2")
install.packages("knitr")
install.packages("magrittr")
install.packages("kableExtra")
setwd(dirname(rstudioapi::getActiveDocumentContext()$path))
library(ggplot2)
library(knitr)
library(magrittr)
library(kableExtra)



# Leggere i dati dal file measurements/sequentialMeasurements.txt
sequential_data <- read.delim("sequentialMeasurements.txt", header = FALSE, sep = " ", dec = ".")

# Leggere i dati dal file measurements/parallelOMP-MPI.txt
parallel_data <- read.delim("parallelOMP-MPIMeasurements.txt", header = FALSE, sep = " ", dec = ".")

# Leggere i dati dal file measurements/parallelOMP-CUDA.txt
cuda_data <- read.delim("parallelOMP-CUDAMeasurements.txt", header = FALSE, sep = " ", dec = ".")

# Selezionare solo la colonna "tempo1" da ciascun dataset
sequential_time <- sequential_data$V2
parallel_time <- parallel_data$V4
cuda_time <- cuda_data$V2

###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################

# Calcolare lo speedup per il programma parallelo OMP-MPI rispetto a quello sequenziale
# Numero di tempi sequenziali
num_sequential_times <- length(sequential_time)

# Numero di tempi paralleli totali
num_parallel_times <- length(parallel_time)

# Calcola lo speedup per ogni gruppo di 16 tempi paralleli rispetto ai tempi sequenziali corrispondenti
speedup_omp_mpi <- rep(NA, num_parallel_times)

for (i in 1:num_sequential_times) {
  start_index <- (i - 1) * 16 + 1
  end_index <- i * 16
  speedup_omp_mpi[start_index:end_index] <- sequential_time[i] / parallel_time[start_index:end_index]
}

# Calcolare lo speedup per il programma CUDA rispetto a quello sequenziale
speedup_cuda <- sequential_time / cuda_time


###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################


# Creare quattro vettori vuoti per contenere i valori estratti
#contiene tutti gli speedup relativi a <1,2,4,8> processi ed 1 thread, ditutt le configurazioni (1000,2000..)ed ottimizzazioni o0, o1 ...
threadmpi1 <- c()
threadmpi2 <- c()
threadmpi3 <- c()
threadmpi4 <- c()

# Numero di iterazioni, ciascuna inizia rispettivamente dal primo, secondo, terzo, quarto elemento
num_iterations <- 4

for (i in 1:num_iterations) {
  # Calcolare l'indice di partenza
  start_index <- i
  
  # Estrai un valore ogni 4 elementi a partire dall'indice di partenza
  selected_values <- speedup_omp_mpi[seq(start_index, length(parallel_time), by = 4)]
  
  # Assegna i valori alla variabile appropriata
  assign(paste0("threadmpi", i), selected_values)
}


###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################



# Calcolare lo speedup lineare
linear_speedup <- 1: length(sequential_time)


###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################
###########################################################################################################################


linear_data <- data.frame(
  NumProcessi = 2^seq(0, 3),  # 2^0, 2^1, 2^2, 2^3
  SpeedupLineare = 2^seq(0, 3)   # Inizializzazione a 0, potrebbe essere opportunamente modificata
)

width <- 10
height <- 6
dpi <- 300
a <- 0
opt <- 0
# Itera attraverso gli insiemi di 4 valori
for (i in seq(1, length(threadmpi1), by = 4)) {
  
  
  
  subset_data <- linear_data
  subset_data$ThreadMPI1 <- threadmpi1[i:(i + 3)]
  subset_data$ThreadMPI2 <- threadmpi2[i:(i + 3)]
  subset_data$ThreadMPI3 <- threadmpi3[i:(i + 3)]
  subset_data$ThreadMPI4 <- threadmpi4[i:(i + 3)]
  
  
  # Determina la cartella in base all'iterazione
  opt_folder <- paste0("../plots/opt", opt)
  
  # Crea la cartella se non esiste
  if (!dir.exists(opt_folder)) {
    dir.create(opt_folder, recursive = TRUE)
  }
  
  # Crea il plot
  plot <- ggplot(subset_data, aes(x = NumProcessi, y = SpeedupLineare)) +
    geom_line(color = "blue", aes()) +
    geom_line(aes(x = NumProcessi, y = ThreadMPI1, color = "1 Thread OMP"), size = 1) +
    geom_line(aes(x = NumProcessi, y = ThreadMPI2, color = "2 Thread OMP"), size = 1) +
    geom_line(aes(x = NumProcessi, y = ThreadMPI3, color = "4 Thread OMP"), size = 1) +
    geom_line(aes(x = NumProcessi, y = ThreadMPI4, color = "8 Thread OMP"), size = 1) +
    labs(x = "Processes", y = "Speedup") +
    theme_minimal() +
    scale_x_continuous(breaks = seq(1, 8, by = 1)) +
    scale_y_continuous(breaks = seq(0, 8, by = 1)) +
    geom_vline(xintercept = seq(1, 8), linetype = "dashed", color = "gray", alpha = 0.5) +
    scale_color_manual(values = c("1 Thread OMP" = "red", "2 Thread OMP" = "green", "4 Thread OMP" = "purple", "8 Thread OMP" = "orange")) +
    scale_linetype_manual(values = c("Ideal" = "solid", "1 Thread OMP" = "solid", "2 Thread OMP" = "solid", "4 Thread OMP" = "solid", "8 Thread OMP" = "solid")) +
    guides(color = guide_legend(title = "Legend"))
  
  # Salva il plot nella cartella specifica
  ggsave(paste0(opt_folder, "/plot", i, ".jpeg"), plot, width = width, height = height, dpi = dpi)
  
  
  
  if (a < 3) {
    a <- a + 1
  } else {
    
    opt <- opt + 1
    a <- 0
  }
}


############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################





x_values <- c(1000, 2000, 5000, 10000)
opt <- 0
for (i in seq(1, length(speedup_cuda), by = 4)) {
  # Incrementa il contatore per la cartella
  
  
  # Selezionare i 4 elementi corrispondenti al gruppo
  subset_speedup <- speedup_cuda[i:(i + 3)]
  
  # Creare il plot
  plot <- ggplot() +
    geom_line(aes(x = x_values, y = subset_speedup), color = "red", linewidth = 1) +
    labs(x = "Problem Dimension", y = "Speedup") +
    theme_minimal() +
    scale_x_continuous(breaks = x_values) +
    geom_vline(xintercept = x_values, linetype = "dashed", color = "gray", alpha = 0.5)
  
  # Determina la cartella in base all'iterazione
  opt_folder <- paste0("../plots/opt", opt)
  
  # Crea la cartella se non esiste
  if (!dir.exists(opt_folder)) {
    dir.create(opt_folder, recursive = TRUE)
  }
  
  # Salvare il plot come immagine con un nome univoco
  ggsave(file.path(opt_folder, paste0("speedupcuda", i, ".png")), plot, width = 6, height = 4, units = "in", dpi = 300)
  opt <- opt + 1
}




for (i in seq(1, length(sequential_time), by=4)) {
  temp_table <- data.frame(
    version = character(),
    elapsed = numeric(),
    speedup = numeric(),
    matrix_size = numeric()
  )
  c<-i
  for(k in x_values){
    temp_table <- rbind(temp_table, c("sequential", sequential_time[c], 1.0, k))
    temp_table <- rbind(temp_table, c("parallel", cuda_time[c], speedup_cuda[c], k))
    c<-c+1
  }
  
  colnames(temp_table) <- c("version", "elapsed", "speedup", "matrix size")
  print(kable(temp_table, format = "latex", row.names = FALSE, booktabs = TRUE) %>%
          kable_styling("striped", full_width = FALSE))
  
  print("\n")
  
  
}















#############################################################################################################
#############################################################################################################
#############################################################################################################
#############################################################################################################


len <- length(speedup_omp_mpi)

# Crea un vettore dei numeri di processori ripetuto fino alla lunghezza di speedup_omp_mpi
processors <- rep(c(1, 2, 4, 8), each = 4, length.out = len)

# Inizializza un vettore per l'efficienza
efficiency <- numeric(len)

# Calcola l'efficienza per ogni elemento
for (i in seq_along(speedup_omp_mpi)) {
  efficiency[i] <- speedup_omp_mpi[i] / processors[i]
}


# Ciclo sui tempi sequenziali
for (i in 1:length(sequential_time)) {
  temp_table <- data.frame(
    version = character(),
    processes = numeric(),
    OMP = numeric(),
    elapsed = numeric(),
    speedup = numeric(),
    efficiency = numeric()
  )
  
  # Aggiungi la riga per la versione sequenziale
  temp_table <- rbind(temp_table, c("sequential", 1, 0, sequential_time[i], 1.0, 1.0))
  
  # Aggiungi le righe per la versione parallela
  for (j in 1:4) {
    for (k in 1:4) {
      temp_table <- rbind(temp_table, c("parallel", 2^(j-1), 2^(k-1), parallel_time[(i-1)*16 + (j-1)*4 + k], speedup_omp_mpi[(i-1)*16 + (j-1)*4 + k], efficiency[(i-1)*16 + (j-1)*4 + k]))
    }
  }
  colnames(temp_table) <- c("version", "processes", "OMP", "elapsed", "speedup", "efficiency")
  # Visualizza la tabella in RStudio
  print(kable(temp_table, format = "latex", row.names = FALSE, booktabs = TRUE) %>%
          kable_styling("striped", full_width = FALSE))
  
  
  print("\n")
  # Esporta la tabella come immagine
  #ggsave(paste0("output_table_", i, ".png"), temp_table, device = "png", width = 8, height = 4, units = "in", dpi = 300)
}

############################################################################################################
############################################################################################################
############################################################################################################
############################################################################################################





