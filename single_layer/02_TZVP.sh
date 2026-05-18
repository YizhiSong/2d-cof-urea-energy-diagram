#!/bin/bash

DIRS=(
  01_part_COF
  01.1_COF_CO2
  01.2_COF_COOH
  02_COF_COOH_N2.02
  03_COF_CO_N2
  04_COF_NCON
  05_COF_NCONH
  06_COF_NCONH2
  07_COF_NHCONH2.02
  08_COF_NH2CONH2
)

MULT_LIST=(9 9 8 10 9 9 6 9 10 9)

MAXCORE=5000
NPROCS=36
FUNCTIONAL="PBE0"
DISPERSION="D3BJ"
BASIS="def2-SVP"
HIGH_BASIS="def2-TZVP"
CHARGE=5

# ===== Main Loop =====
for ((i=0; i<${#DIRS[@]}; i++)); do
    dir="${DIRS[$i]}"
    OPT_MULT="${MULT_LIST[$i]}"
    OPT_DIR="$dir/01-opt-freq/$OPT_MULT"

    if [ ! -d "$OPT_DIR" ]; then
        echo "Warning: directory $OPT_DIR not found, skipping."
        continue
    fi

    if [[ -d "$OPT_DIR/TZVP" ]]; then
        echo "Skipping $OPT_DIR — TZVP folder already exists."
        continue
    fi

    cd "$OPT_DIR"
    mkdir -p TZVP
    cp run_orca.slurm submit.sh TZVP/

    INP_FILE="TZVP/system.inp"
    cat > "$INP_FILE" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $HIGH_BASIS def2/J RIJCOSX TightSCF Opt TightOpt Freq CPCM(WATER)

* xyzfile $CHARGE $OPT_MULT ../system.xyz
EOF

    cd TZVP/
    ./submit.sh
    cd ../../../../
done

SP_DIR="02-TZVP-sp"

# ===== Multiplicity Test =====
for ((i=0; i<${#DIRS[@]}; i++)); do
    dir="${DIRS[$i]}"
    OPT_MULT="${MULT_LIST[$i]}"
    OPT_DIR="01-opt-freq/$OPT_MULT/TZVP"
    MULT_DIR="$SP_DIR/OPT_MULT_${OPT_MULT}/MULT_${OPT_MULT}"

    cd "$dir"
    mkdir -p "$MULT_DIR"
    cp run_orca.slurm submit.sh "$MULT_DIR"

    INP_FILE="$MULT_DIR/system.inp"
    cat > "$INP_FILE" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $HIGH_BASIS def2/J RIJCOSX TightSCF SP CPCM(WATER)

* xyzfile $CHARGE $OPT_MULT ../../../$OPT_DIR/system.xyz
EOF

    cd "$MULT_DIR"
    ./submit.sh
    cd ../../../../
done

