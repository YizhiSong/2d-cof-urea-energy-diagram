#!/bin/bash
# ===== User-defined parameters =====
MAXCORE=5000
NPROCS=36
FUNCTIONAL="PBE0"
DISPERSION="D3BJ"
BASIS="def2-SVP"
SP_BASIS="def2-TZVP"      # Higher basis for single-point
CHARGE=5
MULT_LIST=(1 3 5 7 9)     # Multiplicities to test

INPUT_XYZ="01.xyz"        # Initial geometry
OPT_DIR="01-opt-freq"

# ===== Directory setup =====
for MULT in "${MULT_LIST[@]}"; do
    MULT_DIR="$OPT_DIR/$MULT"
    mkdir -p "$MULT_DIR"
    cp run_orca.slurm submit.sh "$MULT_DIR"
    cp "$INPUT_XYZ" "$MULT_DIR"

# !! ORCA atom index starts from 0
    INP_FILE="$MULT_DIR/system.inp"
    cat > "$INP_FILE" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $SP_BASIS def2/J RIJCOSX TightSCF Opt TightOpt Freq CPCM(WATER)

* xyzfile $CHARGE $MULT $INPUT_XYZ

%geom
  Constraints
    { C 30 C }
    { C 22 C }
    { C 35 C }
    { C 19 C }
    { C 0  C }
    { C 11 C }
    { C 1  C }
  End
End
EOF

    cd "$MULT_DIR"
    ./submit.sh
    cd ../../
done

