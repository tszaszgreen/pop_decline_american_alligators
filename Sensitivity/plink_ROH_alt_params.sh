#!/bin/bash
#SBATCH --job-name=plink_roh_alt_param
#SBATCH --output=plink_roh_alt_param.%j.out
#SBATCH --error=plink_roh_alt_param%j.err

plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param0
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 1500 --out ROH/rev_1161626_param2
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 25 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param3
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 100 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param4
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 100 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param5
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 500 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param6
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 2 --homozyg-kb 250 --out ROH/rev_1161626_param7
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 100 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param8
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 25 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param9
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 0 --homozyg-window-missing 5 --homozyg-kb 250 --out ROH/rev_1161626_param10
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --homozyg-snp 50 --out ROH/rev_1161626_param11
plink --bfile PLINK/alligator_non3rd_degree --homozyg --homozyg-window-snp 50 --homozyg-density 50 --homozyg-gap 200 --homozyg-window-het 2 --homozyg-window-missing 5 --homozyg-kb 250 --homozyg-snp 200 --out ROH/rev_1161626_param12
