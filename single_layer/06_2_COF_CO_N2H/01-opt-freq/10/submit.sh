#!/bin/bash
module load ORCA/6.1.0_avx2
orca -i system.inp -p short.36 -c 36 -m 180gb -s network -d 72:00:00 -e yes -t yes -v 6.1.0
sbatch run_orca.slurm
