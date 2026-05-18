#!/bin/bash
module load ORCA/6.1.0_avx2
orca -i system.inp -p short.36 -c 36 -m 180gb -s network -d 72:00:00 -e yes -t yes -v 6.1.0
awk '/orca \$SLURM_JOB_NAME/{print NR}' run_orca.slurm > l
l=`cat l`
head -n $l run_orca.slurm | awk -v l=$l '(NR<l){print $0}(NR==l){print $0, "&"}' >  run_orca.slurm_
cat << EOF >> run_orca.slurm_
ulimit -a
echo "number of open files:"
while [[ \$(jobs -r | wc -l) -eq 1 ]];
#while [[ \`jobs | awk '{print \$1}'\` -eq 1 ]];
do
	date
	lsof -u \$USER | wc -l
	sleep 10
done
EOF
tail -n +$[l+1] run_orca.slurm >> run_orca.slurm_
mv run_orca.slurm_ run_orca.slurm
sbatch run_orca.slurm
