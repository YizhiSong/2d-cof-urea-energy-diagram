#!/bin/bash
# ===== User-defined parameters =====
MAXCORE=5000
NPROCS=36
FUNCTIONAL="PBE0"
DISPERSION="D3BJ"
BASIS="def2-SVP"
SP_BASIS="def2-TZVP"      # Higher basis for single-point
CHARGE=0
MULTIPLICITY=1

INPUT_XYZ="01.xyz"        # Initial geometry
OPT_DIR="01-opt-freq"
SP_DIR="02-sp"

# ===== Directory setup =====
for DIR in $OPT_DIR $SP_DIR; do
    mkdir -p "$DIR"
    cp run_orca.slurm submit.sh "$DIR"/
done

cp "$INPUT_XYZ" "$OPT_DIR"/

# ==========================================================
# 1. Geometry Optimization and Frequency Calculation
# ==========================================================
cat > "$OPT_DIR/system.inp" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $BASIS def2/J RIJCOSX TightSCF Opt TightOpt Freq CPCM(WATER)

* xyzfile $CHARGE $MULTIPLICITY $INPUT_XYZ
EOF

# ==========================================================
# 2. Single-Point Energy Calculation (high-level basis)
# ==========================================================
cat > "$SP_DIR/system.inp" <<EOF
%maxcore $MAXCORE
%pal
  nprocs $NPROCS
end

! $FUNCTIONAL $DISPERSION $SP_BASIS def2/J RIJCOSX TightSCF SP CPCM(WATER)

* xyzfile $CHARGE $MULTIPLICITY ../$OPT_DIR/system.xyz
EOF


