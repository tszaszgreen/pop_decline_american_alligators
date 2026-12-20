#!/bin/bash

#SBATCH --job-name=alligator_3rd_pruned
#SBATCH --output=alligator_3rd_pruned_%j.out
#SBATCH --error=alligator_3rd_pruned_%j.err
#SBATCH --time=72:00:00
#SBATCH --mem=64G
#SBATCH --cpus-per-task=8

set -Eeuo pipefail

### Inititalize variables
VCF="../VCFs/092225_final_allsites.vcf"
BFILE="SNPS_092225_gt_maf"
SAMPLE_LIST="sample_names.txt"
OUTDIR="third_degree_pruned_analysis"
THREADS=8

mkdir -p "$OUTDIR"/{input,PLINK,ROH,VCFTools,logs}

EXCLUDE_SAMPLES=(
    "GA-1"
    "FL-1"
)

mapfile -t SAMPLES < <(
    awk 'NF {gsub(/\r/, ""); print $1}' "$SAMPLE_LIST"
)

N_ORIGINAL=${#SAMPLES[@]}

### Generate keep and exclude lists
KEEP_PLINK="$OUTDIR/input/keep_plink.txt"
KEEP_VCF="$OUTDIR/input/keep_vcf.txt"

RETAINED_LIST="$OUTDIR/input/retained_samples.tsv"
EXCLUDED_LIST="$OUTDIR/input/excluded_samples.tsv"
PAIR_LIST="$OUTDIR/input/related_pairs.tsv"

: > "$KEEP_PLINK"
: > "$KEEP_VCF"

echo -e "FID\tIID" > "$RETAINED_LIST"
echo "individual" > "$EXCLUDED_LIST"

for sample in "${EXCLUDE_SAMPLES[@]}"; do
    echo "$sample" >> "$EXCLUDED_LIST"
done

echo -e "ID1\tID2" > "$PAIR_LIST"

for pair in "${RELATED_PAIRS[@]}"; do
    echo -e "$pair" >> "$PAIR_LIST"
done

declare -A KEEP_PRESENT

N_RETAINED=0

for sample in "${SAMPLES[@]}"; do

    # Exclude selected individuals.

    skip=false

    for excluded in "${EXCLUDE_SAMPLES[@]}"; do
        if [[ "$sample" == "$excluded" ]]; then
            skip=true
            break
        fi
    done

    if [[ "$skip" == true ]]; then
        continue
    fi

    printf "%s\t%s\n" "$sample" "$sample" >> "$KEEP_PLINK"
    printf "%s\n" "$sample" >> "$KEEP_VCF"
    printf "%s\t%s\n" "$sample" "$sample" >> "$RETAINED_LIST"
    KEEP_PRESENT["$sample"]=1
    ((N_RETAINED+=1))

done

### Make pruned PLINK dataset

PRUNED_BFILE="$OUTDIR/PLINK/alligator_non3rd_degree"

plink \
    --bfile "$BFILE" \
    --allow-extra-chr \
    --keep "$KEEP_PLINK" \
    --make-bed \
    --threads "$THREADS" \
    --out "$PRUNED_BFILE"

### Make new VCF without pruned individuals

PRUNED_VCF_PREFIX="$OUTDIR/VCFTools/alligator_non3rd_degree"

vcftools \
    --vcf "$VCF" \
    --keep "$KEEP_VCF" \
    --recode \
    --recode-INFO-all \
    --out "$PRUNED_VCF_PREFIX"

PRUNED_VCF="${PRUNED_VCF_PREFIX}.recode.vcf"

### Redo PLINK analysis

plink \
    --bfile "$PRUNED_BFILE" \
    --allow-extra-chr \
    --het \
    --homozyg \
    --homozyg-density 50 \
    --homozyg-gap 200 \
    --homozyg-kb 1000 \
    --homozyg-window-het 2 \
    --homozyg-window-missing 5 \
    --homozyg-window-snp 50 \
    --threads "$THREADS" \
    --out "$OUTDIR/ROH/alligator_non3rd_degree"

### Redo VCFtools analysis

vcftools \
    --vcf "$PRUNED_VCF" \
    --site-pi \
    --out "$OUTDIR/VCFTools/nuc_div"

vcftools \
    --vcf "$PRUNED_VCF" \
    --het \
    --out "$OUTDIR/VCFTools/het"

### Save metadata

{
    echo "Third-degree-pruned alligator analysis"
    echo "Date: $(date)"
    echo "Original sample count: $N_ORIGINAL"
    echo "Retained sample count: $N_RETAINED"
    echo "Excluded individuals: ${EXCLUDE_SAMPLES[*]}"
    echo "Related pairs evaluated:"
    printf '%s\n' "${RELATED_PAIRS[@]}"
} > "$OUTDIR/analysis_manifest.txt"
