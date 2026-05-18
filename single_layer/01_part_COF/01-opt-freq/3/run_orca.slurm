#!/bin/bash
#
#SBATCH --job-name=system           ## Name of the input file without extension
#SBATCH -e slurm-%j.err
#SBATCH -o slurm-%j.out
#SBATCH --exclusive
#SBATCH --ntasks-per-node=36       ## Number of tasks per node
#SBATCH --cpus-per-task=1          ## Number of cpus used per task
#SBATCH --nodes=1                  ## Number of nodes to be used
#SBATCH --mem=180G                 ## Memory per node to be used
#SBATCH -p short.36                ## Partition/jobqueue to be used
#SBATCH -t 72:00:00

inputext=inp                       ## extension of the input file
outext=out                         ## extension of the output file
scratch=/storage/nas_scr         ## Use either network attached storage(/storage/nas_scr) or local drive(/storage/local_scr)
dt=$(date +'%d%b%y-%H%M')
outfil=${SLURM_JOB_NAME}_${dt}.$outext

#Load required modules and set location of orca executable
module purge
module load ORCA/6.1.0_avx2
export ORCA_HOME=/cm/shared/apps/ORCA/6.1.0_shared_ompi418
export NBOEXE=/cm/shared/apps/NBO/7.0/build_1/bin/nbo7.i4.exe
export GENEXE=/cm/shared/apps/NBO/7.0/build_1/bin/gennbo.i4.exe
export OMPI_MCA_btl=^openib

echo 'Nodes = '$SLURM_JOB_NODELIST

#Check and create user directory under $scratch, if needed
if [ ! -d $scratch/$USER ]
then
        mkdir -p $scratch/$USER
fi

#Execute orca
(/usr/bin/time -p ${ORCA_HOME}/orca $SLURM_JOB_NAME.$inputext > $outfil)

#After job completion, delete temporary files
rm -r *tmp*
rm -r slurm-*

exit 0
