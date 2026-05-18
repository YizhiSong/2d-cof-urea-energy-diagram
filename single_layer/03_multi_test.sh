#!/bin/bash
# ==========================================================
# Extract FINAL SINGLE POINT ENERGY from multiplicity tests
# ==========================================================

DIRS=(01_part_COF  02_COF_COOH_N2  03_COF_CO_N2  04_COF_NCON  05_COF_NCONH  06_COF_NCONH2  07_COF_NHCONH2  08_COF_NH2CONH2)

OUTFILE="results_multiplicity.txt"
> "$OUTFILE"   # clear previous output

# Write header
{
	printf "%-20s %-10s %-20s\n" "System" "Mult" "Energy (Eh)"
	printf "%-20s %-10s %-20s\n" "------" "----" "------------"
} >> "$OUTFILE"

for dir in "${DIRS[@]}"; do
    subdir="$dir/00-multiplicity-test"
    if [ -d "$subdir" ]; then
        declare -A energy_map
        declare -A file_map
        lowest_energy=999999
        best_mult=""

        # --- Loop over multiplicity subfolders ---
        for mdir in "$subdir"/*/; do
            [ -d "$mdir" ] || continue
            mult=$(basename "$mdir")
            outfile=$(ls "$mdir"/*.out 2>/dev/null | head -n1)
            if [ -f "$outfile" ]; then
                energy=$(grep "FINAL SINGLE POINT ENERGY" "$outfile" | awk '{print $5}' | tail -n1)
                if [[ -n "$energy" ]]; then
                    energy_map["$mult"]=$energy
                    file_map["$mult"]=$outfile
                    # Check if lowest
                    awk -v e="$energy" -v l="$lowest_energy" 'BEGIN{exit !(e<l)}'
                    if [ $? -eq 0 ]; then
                        lowest_energy=$energy
                        best_mult=$mult
                    fi
                else
                    energy_map["$mult"]="NaN"
                fi
            else
                energy_map["$mult"]="No .out file"
            fi
        done

        # --- Write results for this system ---
        for mult in "${!energy_map[@]}"; do
            val=${energy_map[$mult]}
            mark=""
            # Mark lowest energy multiplicity
            if [[ "$mult" == "$best_mult" ]]; then
                mark="  <== lowest"
            fi
            printf "%-20s %-10s %-20s%s\n" "$dir" "$mult" "$val" "$mark" >> "$OUTFILE"
        done

        printf "%-20s %-10s %-20s\n" "------" "----" "------------" >> "$OUTFILE"
        unset energy_map file_map
    else
        printf ">>> %s : directory not found\n" "$subdir" >> "$OUTFILE"
        printf "%-20s %-10s %-20s\n" "------" "----" "------------" >> "$OUTFILE"
    fi
done

echo "Results written to $OUTFILE"

