#!/bin/bash
# ============================================================
# Compute Gibbs free energies and reaction diagram with CHE
# ============================================================

WORKFLOW="B"   # set to "A" or "B"

case "$WORKFLOW" in
  A)
    DIRS=(
        01_part_COF
        02_COF_CO2
        03_COF_COOH
        04_COF_COOH_N2
        05_COF_CO_N2
        06_COF_NCON
      	07_COF_NCONH
      	08_COF_NCONH2
      	09_COF_NHCONH2
      	10_COF_NH2CONH2
    )
    MULT_LIST=(9 9 10 10 9 9 10 9 10 9)

    CHE_STEPS=(0 0 1 1 2 2 3 4 5 6)  # (H+ + e-) pairs added relative to initial state
    CO2_STEPS=(0 1 1 1 1 1 1 1 1 1) # CO2 added relative to initial state
    N2_STEPS=(0 0 0 1 1 1 1 1 1 1)
    H2O_STEPS=(0 0 0 0 1 1 1 1 1 1) # H2O produced relative to initial state
    ;;

  B)
    DIRS=(
        01_part_COF
        02_COF_CO2
        03_COF_COOH
        04_COF_COOH_N2
        05_COF_CO_N2
        06_2_COF_CO_N2H
        07_2_COF_CO_NHNH     # B-2: 07_4_COF_CO_N2H2
        08_2_COF_NHCONH      # B-2: 08_COF_NCONH2
        09_COF_NHCONH2
        10_COF_NH2CONH2
    )
    MULT_LIST=(9 9 10 10 9 10 9 9 10 9)

    CHE_STEPS=(0 0 1 1 2 3 4 4 5 6)  # (H+ + e-) pairs added relative to initial state
    CO2_STEPS=(0 1 1 1 1 1 1 1 1 1) # CO2 added relative to initial state
    N2_STEPS=(0 0 0 1 1 1 1 1 1 1)
    H2O_STEPS=(0 0 0 0 1 1 1 1 1 1) # H2O produced relative to initial state
    ;;
esac

EH_TO_EV=27.211386  # 1 Hartree = 27.211386 eV
U_APPLIED=-0.553    # Applied potential in V (CHE correction, SHE)
pH=1.0
T=298.15       # Temperature (K)

KB=8.617333262e-5   # eV/K
PH_FACTOR=$(awk -v kb="$KB" -v t="$T" 'BEGIN{printf "%.6f", kb*t*log(10)}')

# --- Gas-phase molecule energies: [E_sp, ZPE, TS] in eV ---
declare -A CO2 N2 H2O H2
CO2=( [E]=-5128.535273 [ZPE]=0.323291 [TS]=0.660351 )
N2=(  [E]=-2978.207353 [ZPE]=0.156962 [TS]=0.591607 )
H2O=( [E]=-2078.6350424 [ZPE]=0.584650 [TS]=0.582739 )
H2=(  [E]=-31.790455482 [ZPE]=0.273761 [TS]=0.402735 )

# --- Calculate gas-phase Gibbs energies (eV) ---
#G_CO2=$(awk -v e="${CO2[E]}" -v z="${CO2[ZPE]}" -v t="${CO2[TS]}" 'BEGIN{printf "%.6f", e+z-t}')
#G_N2=$(awk  -v e="${N2[E]}"  -v z="${N2[ZPE]}"  -v t="${N2[TS]}"  'BEGIN{printf "%.6f", e+z-t}')
#G_H2O=$(awk -v e="${H2O[E]}" -v z="${H2O[ZPE]}" -v t="${H2O[TS]}" 'BEGIN{printf "%.6f", e+z-t}')
#G_H2=$(awk  -v e="${H2[E]}"  -v z="${H2[ZPE]}"  -v t="${H2[TS]}"  'BEGIN{printf "%.6f", e+z-t}')

G_CO2_Eh=-188.47913921   # -188.25634671 for SVP
G_N2_Eh=-109.46005902    # -109.32901841 for SVP
G_H2O_Eh=-76.37390240
G_H2_Eh=-1.16983880
G_CO2=$(awk -v e="$G_CO2_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", e*c}')
G_N2=$(awk -v e="$G_N2_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", e*c}')
G_H2O=$(awk -v e="$G_H2O_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", e*c}')
G_H2=$(awk -v e="$G_H2_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", e*c}')
G_CHE=$(awk -v g="$G_H2" 'BEGIN{printf "%.6f", g/2.0}')
G_SHIFT=$(awk -v u="$U_APPLIED" -v p="$pH" -v k="$PH_FACTOR" 'BEGIN{printf "%.6f", -u - k*p}' )

OUTFILE="results_energy.txt"
PLOTFILE="plot_data.dat"
> "$OUTFILE"   # clear previous output
> "$PLOTFILE"

printf "%-20s %-6s %-15s %-15s %-15s %-15s %-15s\n" \
	  "System" "Mult" "E_sp(eV)" "ZPE(eV)" "TS(eV)" "G(eV)" "G_CHE(eV)" >> "$OUTFILE"
printf "%-20s %-6s %-15s %-15s %-15s %-15s %-15s\n" \
	  "------" "----" "--------" "--------" "--------" "--------" "--------" >> "$OUTFILE"

G_values=()
G_CHE_values=()
Names=()

# ---------- main loop ----------
for ((i=0; i<${#DIRS[@]}; i++)); do
    dir="${DIRS[$i]}"
    OPT_MULT="${MULT_LIST[$i]}"

    if [ ! -d "$dir" ]; then
        echo "Warning: directory $dir not found, skipping." >> "$OUTFILE"
        continue
    fi

    # --- Single-point energy ---
#    sp_out=$(ls "$dir"/02-TZVP-sp/OPT_MULT_${OPT_MULT}/MULT_${OPT_MULT}/*.out 2>/dev/null | tail -n1)
    sp_out=$(ls "$dir"/01-opt-freq/${OPT_MULT}/*.out 2>/dev/null | tail -n1)
    if [[ -z "$sp_out" ]]; then
        echo "$dir: SP output not found" >> "../$OUTFILE"
        cd ..
        continue
    fi
    Energy_Eh=$(grep "FINAL SINGLE POINT ENERGY" "$sp_out" | awk '{print $5}' | tail -n1)
    Energy=$(awk -v e="$Energy_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", e*c}')

    # --- ZPE and TS ---
    freq_out=$(ls "$dir"/01-opt-freq/$OPT_MULT/*.out 2>/dev/null | tail -n1)
    if [[ -z "$freq_out" ]]; then
        echo "$dir: frequency output not found" >> "../$OUTFILE"
        cd ..
        continue
    fi
    ZPE_Eh=$(grep "Zero point energy" "$freq_out" | awk '{print $5}')
    TS_Eh=$(grep "Final entropy term" "$freq_out" | awk '{print $5}')
#    ZPE_Eh=0  # TEST
#    TS_Eh=0  # TEST
    ZPE=$(awk -v z="$ZPE_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", z*c}')
    TS=$(awk -v t="$TS_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", t*c}')

    # --- Gibbs free energy (eV) ---
#    G=$(awk -v e="$Energy" -v z="$ZPE" -v t="$TS" 'BEGIN{printf "%.6f", e + z - t}')
    G_Eh=$(grep "Final Gibbs free energy" "$freq_out" | awk '{print $6}' | tail -n1)
    G=$(awk -v t="$G_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", t*c}')

    # --- Add CHE correction and gas-phase molecules ---
    che="${CHE_STEPS[$i]}"
    nCO2="${CO2_STEPS[$i]}"
    nN2="${N2_STEPS[$i]}"
    nH2O="${H2O_STEPS[$i]}"

    # G_total = G - n_CO2*G_CO2 - n_N2*G_N2 + n_H2O*G_H2O - n_CHE*(0.5*G_H2) - n_CHE*G_SHIFT
    G_total=$(awk -v g="$G" -v nco2="$nCO2" -v gnco2="$G_CO2" \
                     -v nn2="$nN2" -v gnn2="$G_N2" \
                     -v nh2o="$nH2O" -v gh2o="$G_H2O" \
                     -v nche="$che" -v gh2="$G_CHE" \
                     -v g_shift="$G_SHIFT" \
		     'BEGIN{printf "%.6f", g - nco2*gnco2 - nn2*gnn2 + nh2o*gh2o - nche*gh2 - nche*g_shift}')

    printf "%-20s %-6s %-15s %-15s %-15s %-15s %-15s\n" \
      "$dir" "$OPT_MULT" "$Energy" "$ZPE" "$TS" "$G" "$G_total" >> "$OUTFILE"

    # store for relative energy diagram
    G_values+=("$G")
    G_CHE_values+=("$G_total")
    Names+=("$dir")
done

# ---------- relative energies ----------
echo "" >> "$OUTFILE"
echo "Relative Gibbs free energies (CHE-corrected, eV):" >> "$OUTFILE"
ref="${G_CHE_values[0]}"

for ((i=0; i<${#G_CHE_values[@]}; i++)); do
    rel=$(awk -v g="${G_CHE_values[$i]}" -v r="$ref" 'BEGIN{printf "%.6f", g - r}')
    printf "%-25s %-10s %-15s\n" "${Names[$i]}" "${MULT_LIST[$i]}" "$rel" >> "$OUTFILE"
    echo "$i  $rel  # ${Names[$i]}" >> "$PLOTFILE"
done

echo "-------------------------------------------------------" >> "$OUTFILE"
echo "Free energy data written to: $OUTFILE" 
echo "Plot data written to:       $PLOTFILE"

