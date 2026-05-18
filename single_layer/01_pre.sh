#!/bin/bash

DIRS=(02_COF_CO2 03_COF_COOH  04_COF_COOH_N2  05_COF_CO_N2  06_COF_NCON  07_COF_NCONH  08_COF_NCONH2  09_COF_NHCONH2  10_COF_NH2CONH2)

for dir in "${DIRS[@]}"; do
    cp template/* $dir/
done


