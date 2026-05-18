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

#Create job specific temporary directory under the user directory on $scratch
TMPDIR=$scratch/$USER/slurm_$SLURM_JOBID
mkdir -p $TMPDIR

#Copy input file to the job specific temporary directory
cp $SLURM_SUBMIT_DIR/$SLURM_JOB_NAME.$inputext $TMPDIR/.

#Check for Hessian file and if present, copy it to the job specific temporary directory
for ChkHess in GSHESSIAN ESHESSIAN TSHESSIAN ;
  do
          hessfile=$(cat $SLURM_JOB_NAME.$inputext|grep -oP "(?<=${ChkHess} )[^ ]*"| sed 's/"//g')
          if [ "$hessfile" ]; then
          cp $SLURM_SUBMIT_DIR/$hessfile $TMPDIR/.
          fi
done

#Check for GBW file and if present, copy it to the job specific temporary directory
gbwfile=$(cat $SLURM_JOB_NAME.$inputext|grep -oP "(?<=%moinp )[^ ]*"| sed 's/"//g')
if [ "$gbwfile" ]; then
	cp $SLURM_SUBMIT_DIR/$gbwfile $TMPDIR/.
fi

#Check for XYZ file and if present, copy it to the job specific temporary directory
coofile=$(cat $SLURM_JOB_NAME.$inputext|grep "xyzfile"|awk '{ print $NF }')
if [ "$coofile" ]; then
        cp $SLURM_SUBMIT_DIR/$coofile $TMPDIR/.
fi

#Create symlink inside the job submission directory pointing to the job specific temporary directory
if [ "$scratch" == "/storage/local_scr" ]; then
       tmpdirloc=/storage/cnode_lscr/$SLURM_JOB_NODELIST
elif [ "$scratch" == "/storage/nas_scr" ]; then
        tmpdirloc=/storage/nas_scr
fi
ln -fs  $tmpdirloc/$USER/slurm_$SLURM_JOBID/$outfil $SLURM_SUBMIT_DIR/$outfil

#Execute ORCA
cd $TMPDIR
(/usr/bin/time -p ${ORCA_HOME}/orca $SLURM_JOB_NAME.$inputext > $outfil) &
ulimit -a
echo "number of open files:"
while [[ $(jobs -r | wc -l) -eq 1 ]];
#while [[ `jobs | awk '{print $1}'` -eq 1 ]];
do
	date
	lsof -u $USER | wc -l
	sleep 10
done

#After job completion, copy the output files to the job submission directory, delete symlink and job specific temporary directory
rm -r $TMPDIR/*tmp*
rm -r $TMPDIR/slurm-*
rm -r $SLURM_SUBMIT_DIR/slurm_$SLURM_JOBID
rm $SLURM_SUBMIT_DIR/$outfil
cp $TMPDIR/* $SLURM_SUBMIT_DIR/.
cd $SLURM_SUBMIT_DIR
rm -rf $TMPDIR

exit 0
