#!/bin/bash

#SBATCH --job-name=stairway_Perm
#SBATCH --error=stairwayPerm.%J.err
#SBATCH --output=stairwayPerm.%J.out

#conda activate Trimmomatic 

vcftools --remove-indv AL --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noAL.vcf
vcftools --remove-indv AR --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noAR.vcf
vcftools --remove-indv FL-1 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noFL-1.vcf
vcftools --remove-indv FL-2 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noFL-2.vcf
vcftools --remove-indv FL-3 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noFL-3.vcf
vcftools --remove-indv GA-1 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noGA-1.vcf
vcftools --remove-indv GA-2 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noGA-2.vcf
vcftools --remove-indv GA-3 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noGA-3.vcf
vcftools --remove-indv LA-1 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noLA-1.vcf
vcftools --remove-indv LA-2 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noLA-2.vcf
vcftools --remove-indv LA-3 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noLA-3.vcf
vcftools --remove-indv MS-1 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noMS-1.vcf
vcftools --remove-indv MS-2 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noMS-2.vcf
vcftools --remove-indv MS-3 --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noMS-3.vcf
vcftools --remove-indv NC --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noNC.vcf
vcftools --remove-indv OK --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noOK.vcf
vcftools --remove-indv SC --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noSC.vcf
vcftools --remove-indv TXAR --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noTXAR.vcf
vcftools --remove-indv TX --vcf alligator19_all_sites_filtered_intergenic.vcf --recode --out noTX.vcf

for file in *vcf.recode.vcf; do
basename="${file%.vcf.recode.vcf}"
dadi-cli GenerateFs --vcf ${file} --pop-info ${basename}.popfile.txt --pop-ids P1 --projections 19 --output ${basename}.folded.fs
done

# Redo StairwayPlot2 blueprint files with these SFS and run those separately



