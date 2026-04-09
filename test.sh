#!/bin/bash
#SBATCH --job-name=test
#SBATCH --nodes=10
#SBATCH --ntasks-per-node=1
#SBATCH --output=~/test_%N_%j.out

echo "Running on host: $(hostname)"
echo "Date: $(date)"
echo "CPU info: $(nproc) cores"
echo "Memory: $(free -h | awk '/Mem:/ {print $2}')"
echo "User: $(whoami)"
sleep 5
echo "Done."
