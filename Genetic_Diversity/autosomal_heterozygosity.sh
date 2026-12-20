#!/bin/bash

#SBATCH --job-name=gator_auto
#SBATCH --error=gator_auto.%J.err
#SBATCH --output=gator_auto.%J.out
#SBATCH --mem=50G

mkdir -p Genomescope

for file in *.fasta; do
jellyfish count -m 21 -s 25000000000 -t 16 -C ${file} -o ${file%%.*}.jf
done

for file in *.jf; do
jellyfish histo -t 10 $file > ${file}.histo
done

for hist in *.histo; do
genomescope2 -i "$hist" -o "Genomescope/${hist%.histo}" -k 21
done

