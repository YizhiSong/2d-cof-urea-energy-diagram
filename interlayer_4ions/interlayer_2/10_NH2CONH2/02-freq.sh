#!/bin/bash
# ===== User-defined parameters =====
MAXCORE=5000
NPROCS=36
FUNCTIONAL="PBE0"
DISPERSION="D3BJ"
BASIS="def2-SVP"
SP_BASIS="def2-TZVP"      # Higher basis for single-point
CHARGE=10

OPT_MULT=17
MULT_LIST=(17)     # Multiplicities to test

TEST_DIR="02-freq-test"
OPT_DIR="01-opt-freq"

# ===== Multiplicity Test =====
for MULT in "${MULT_LIST[@]}"; do
    MULT_DIR="$TEST_DIR/OPT_MULT_${OPT_MULT}/MULT_${MULT}"
    mkdir -p "$MULT_DIR"
    cp run_orca.slurm submit.sh "$MULT_DIR"
    cp "$OPT_DIR/$OPT_MULT/system.xyz" "$MULT_DIR/01.xyz"

    INP_FILE="$MULT_DIR/system.inp"
    cat > "$INP_FILE" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $BASIS def2/J RIJCOSX TightSCF Freq CPCM(WATER)

* xyzfile $CHARGE $MULT 01.xyz
EOF

    cd "$MULT_DIR"
    ./submit.sh
    cd ../../../
done


