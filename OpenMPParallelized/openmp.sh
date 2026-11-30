#!/usr/bin/env zsh

#SBATCH -J openmpSlurm
#SBATCH -o openmpSlurm-%j.out 
#SBATCH -e openmpSlurm-%j.err
#SBATCH -p instruction
#SBATCH -t 0-00:45:00
#SBATCH --mem=16G
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20

g++ main.cpp MD5.cpp wordGen.cpp -Wall -O3 -std=c++17 -o main -fopenmp

export OMP_CANCELLATION=true

./main zzzzzzzzzz 20