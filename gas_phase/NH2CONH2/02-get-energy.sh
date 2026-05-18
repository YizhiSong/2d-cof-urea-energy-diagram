#!/bin/bash
# ================================================
# Extract final energies from ORCA outputs
# ================================================

# Conversion constants
EH_TO_EV=27.211386  # 1 Hartree = 27.211386 eV

cd 02-sp
Energy_Eh=$(grep "FINAL SINGLE POINT ENERGY" *.out | awk '{print $5}')
Energy=$(awk -v e="$Energy_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", e*c}')
printf "%-25s %-15s\n" "Single Point Energy (eV)" "$Energy"
cd ../

cd 01-opt-freq
ZPE_Eh=$(grep "Zero point energy" *.out | awk '{print $5}')
TS_Eh=$(grep "Final entropy term" *.out | awk '{print $5}')	    
ZPE=$(awk -v z="$ZPE_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", z*c}')
TS=$(awk -v t="$TS_Eh" -v c="$EH_TO_EV" 'BEGIN{printf "%.6f", t*c}')
printf "%-25s %-15s\n" "ZPE (eV)" "$ZPE"
printf "%-25s %-15s\n" "TS (eV)" "$TS"
cd ../

