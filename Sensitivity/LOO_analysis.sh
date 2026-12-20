#!/bin/bash

#SBATCH --job-name=alligator_LOO
#SBATCH --output=alligator_LOO_%j.out
#SBATCH --error=alligator_LOO_%j.err
#SBATCH --time=72:00:00
#SBATCH --mem=64G
#SBATCH --cpus-per-task=8

set -Eeuo pipefail

# conda activate plink1.9

### Initialize variables
VCF="092225_final_allsites.vcf"
BFILE="SNPS_092225_gt_maf"
SAMPLE_LIST="sample_names.txt"
OUTDIR="."
THREADS=8

### Set up project directories
mkdir -p "$OUTDIR"/{iterations,consolidated_results,logs}

# Manifest so you know where everything is
MANIFEST="$OUTDIR/consolidated_results/manifest.tsv"
echo -e "excluded_sample\tretained_samples\tstatus" > "$MANIFEST"

mapfile -t SAMPLES < <(grep -v '^[[:space:]]*$' "$SAMPLE_LIST" | tr -d '\r')
ORIGINAL_N=$(awk -F'\t' '/^#CHROM/ {print NF-9; exit}' "$VCF")
N_RETAINED=$((ORIGINAL_N - 1))

### Helper functions
run_plink() {

    local EXCLUDE=$1
    local OUT=$2

    mkdir -p "$OUT"
    
    # Generate PLINK script
    printf "%s\t%s\n" "$EXCLUDE" "$EXCLUDE" > "$OUT/remove.txt"

    plink \
        --bfile "$BFILE" \
        --allow-extra-chr \
        --remove "$OUT/remove.txt" \
        --het \
        --homozyg \
        --homozyg-density 50 \
        --homozyg-gap 200 \
        --homozyg-kb 1000 \
        --homozyg-window-het 2 \
        --homozyg-window-missing 5 \
        --homozyg-window-snp 50 \
        --out "$OUT/SNPS_092225_gt_maf"

}

run_vcftools() {

    local EXCLUDE=$1
    local OUT=$2

    mkdir -p "$OUT"

    # Nucleotide diversity/pi
    vcftools \
        --vcf "$VCF" \
        --remove-indv "$EXCLUDE" \
        --site-pi \
        --out "$OUT/nuc_div"

    # Individual heterozygosity
    vcftools \
        --vcf "$VCF" \
        --remove-indv "$EXCLUDE" \
        --het \
        --out "$OUT/het"

}

### LOO iterations

for EXCLUDE in "${SAMPLES[@]}"; do

    echo "Excluding: $EXCLUDE"
    ITER_DIR="$OUTDIR/iterations/exclude_${EXCLUDE}"

    mkdir -p "$ITER_DIR"

    STATUS="SUCCESS"

    # Run PLINK
    if ! run_plink "$EXCLUDE" "$ITER_DIR/PLINK"; then
        echo "PLINK failed for $EXCLUDE"
        STATUS="FAILED_PLINK"
    fi

    # Run VCFtools
    if ! run_vcftools "$EXCLUDE" "$ITER_DIR/VCFTools"; then
        echo "VCFtools failed for $EXCLUDE"

        if [[ "$STATUS" == "SUCCESS" ]]; then
            STATUS="FAILED_VCFTOOLS"
        else
            STATUS="${STATUS}+FAILED_VCFTOOLS"
        fi
    fi

    # Record iteration
    echo -e "${EXCLUDE}\t${N_RETAINED}\t${STATUS}" >> "$MANIFEST"

    echo "Finished: $EXCLUDE"

done

echo "All leave-one-out iterations completed."
echo "Manifest: $MANIFEST"
