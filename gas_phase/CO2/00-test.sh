#!/bin/bash
# ===== User-defined parameters =====
MAXCORE=5000
NPROCS=36
FUNCTIONAL="PBE0"
DISPERSION="D3BJ"
BASIS="def2-SVP"
SP_BASIS="def2-TZVP"      # Higher basis for single-point
CHARGE=5

MULT_LIST=(7 8 9)     # Multiplicities to test

INPUT_XYZ="01.xyz"        # Initial geometry
TEST_DIR="00-multiplicity-test"

# ===== Multiplicity Test =====
for MULT in "${MULT_LIST[@]}"; do
    MULT_DIR="$TEST_DIR/$MULT"
    mkdir -p "$MULT_DIR"
    cp run_orca.slurm submit.sh "$MULT_DIR"
    cp "$INPUT_XYZ" "$MULT_DIR"

    INP_FILE="$MULT_DIR/system.inp"
    cat > "$INP_FILE" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $SP_BASIS def2/J RIJCOSX TightSCF SP CPCM(WATER)

* xyzfile $CHARGE $MULT $INPUT_XYZ
EOF

    cd "$MULT_DIR"
    ./submit.sh
    cd ../../
done


