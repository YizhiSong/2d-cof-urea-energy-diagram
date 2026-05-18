#!/bin/bash
# ===== User-defined parameters =====
MAXCORE=5000
NPROCS=36
FUNCTIONAL="PBE0"
DISPERSION="D3BJ"
BASIS="def2-SVP"
SP_BASIS="def2-TZVP"      # Higher basis for single-point
CHARGE=5

OPT_MULT=9
MULT_LIST=(7 9 11)     # Multiplicities to test

TEST_DIR="02-sp-test"
OPT_DIR="01-opt-freq"

# ===== Multiplicity Test =====
for MULT in "${MULT_LIST[@]}"; do
    MULT_DIR="$TEST_DIR/OPT_MULT_${OPT_MULT}/MULT_${MULT}"
    mkdir -p "$MULT_DIR"
    cp run_orca.slurm submit.sh "$MULT_DIR"

    INP_FILE="$MULT_DIR/system.inp"
    cat > "$INP_FILE" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $SP_BASIS def2/J RIJCOSX TightSCF SP CPCM(WATER)

* xyzfile $CHARGE $MULT ../../../$OPT_DIR/$OPT_MULT/TZVP/system.xyz
EOF

    cd "$MULT_DIR"
    ./submit.sh
    cd ../../../
done


