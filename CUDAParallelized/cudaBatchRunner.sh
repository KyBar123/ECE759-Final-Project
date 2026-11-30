#!/usr/bin/env zsh
#SBATCH -p instruction
#SBATCH --ntasks=1
#SBATCH --gpus-per-task=1
#SBATCH --time=0-00:05:00
#SBATCH -J MD5HashJob
#SBATCH --mem=8G
#SBATCH -o CudaOut.out -e CudaErr.err


cd $SLURM_SUBMIT_DIR

echo $SLURM_ARRAY_TASK_ID;

# load the gcc for compiling C++ programs
module load gcc/13.2.0


# load the nvcc for compiling cuda programs 
module load nvidia/cuda



nvcc main.cu MD5.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o cudaMD5

./cudaMD5 "apple"