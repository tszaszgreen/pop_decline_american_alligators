# Calculate stats for nucleotide diversity across the genome

### Load libraries
library(ggplot2)
library(dplyr)
library(readr)
library(ggridges)
library(data.table)
library(ggsave)
library(viridis)

### Import data
pi.chrom1 <- read.table("Pi/Chrom_Pi/101525_chr1_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom2 <- read.table("Pi/Chrom_Pi/101525_chr2_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom3 <- read.table("Pi/Chrom_Pi/101525_chr3_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom4 <- read.table("Pi/Chrom_Pi/101525_chr4_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom5 <- read.table("Pi/Chrom_Pi/101525_chr5_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom6 <- read.table("Pi/Chrom_Pi/101525_chr6_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom7 <- read.table("Pi/Chrom_Pi/101525_chr7_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom8 <- read.table("Pi/Chrom_Pi/101525_chr8_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom9 <- read.table("Pi/Chrom_Pi/101525_chr9_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom10 <- read.table("Pi/Chrom_Pi/101525_chr10_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom11 <- read.table("Pi/Chrom_Pi/101525_chr11_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom12 <- read.table("Pi/Chrom_Pi/101525_chr12_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom13 <- read.table("Pi/Chrom_Pi/101525_chr13_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom14 <- read.table("Pi/Chrom_Pi/101525_chr14_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom15 <- read.table("Pi/Chrom_Pi/101525_chr15_SNP.windowed.pi", sep = '\t', header = TRUE)
pi.chrom16 <- read.table("Pi/Chrom_Pi/101525_chr16_SNP.windowed.pi", sep = '\t', header = TRUE)

# Claudia theme taken from Martin et al. https://doi.org/10.5061/dryad.ksn02v75k
theme_claudia <- function(addlegend = FALSE)
{
  theme_bw()+
    #theme(plot.title = element_text(color="red", size=8, face="bold"))+
    theme(axis.text.y =element_text(size=12),
          axis.title.y =element_text(size=25, angle = 360, vjust = 0.45),
          axis.title.x =element_text(size=15))+
    theme(strip.text.x = element_text(size = 12, colour = "black", angle = 0))+
    theme(axis.text.x=element_blank(),
          axis.ticks.x=element_blank(),
          legend.position="none",
          panel.border = element_blank(),
          panel.grid.major.x = element_blank(),
          panel.grid.minor.x = element_blank(),
          panel.spacing.x = unit(0, "lines"))+
    theme(strip.background = element_blank())
}

all.pi <- rbind(pi.chrom1, pi.chrom2, pi.chrom3, pi.chrom4, pi.chrom5, pi.chrom6, pi.chrom7, pi.chrom8,
                pi.chrom9, pi.chrom10, pi.chrom11, pi.chrom12, pi.chrom13, pi.chrom14, pi.chrom15, pi.chrom16)

all.pi$CHROM <- factor(all.pi$CHROM,
                   levels = c("NC_081824.1","NC_081825.1",	"NC_081826.1",	"NC_081827.1",	"NC_081828.1",	"NC_081829.1",	"NC_081830.1",
                  "NC_081831.1",	"NC_081832.1",	"NC_081833.1",	"NC_081834.1",	"NC_081835.1",	"NC_081836.1",	"NC_081837.1",
                  "NC_081838.1",	"NC_081839.1"),
                   labels = c("1","2","3", "4", "5", "6", "7", "8",
                              "9", "10", "11", "12", "13", "14", "15", "16"))

# Convert to data.tables
pi_dt <- as.data.table(all.pi)

#Calculate mean genome-wide pi
mean_pi <- mean(pi_dt$PI, na.rm = TRUE)
print(mean_pi)

# Calculate mean pi by chromosome
mean_pi_chrom <- pi_dt[, .(
  PI_mean = mean(PI, na.rm = TRUE)
), by = CHROM]

print(mean_pi_chrom)

### Plot pi by chromosomes, narrow, illustrative first chromosome, all sites pi
pi.plot <- ggplot(all.pi,aes(x = BIN_START/1e6, y = PI, color = PI))+
  ggtitle("Chromosomal Nucleotide Diversity")+
  xlab("Genomic Position (Mb)")+
  ylab(expression(pi))+
  facet_wrap(CHROM ~ ., scales = "free")+
  geom_point() + scale_color_viridis(option = "D") + theme(axis.text.x = element_text(size=16, angle=0),
                                                           axis.text.y = element_text(size=12, angle=45), 
                                                           axis.title.x = element_text(size=14), 
                                                           axis.title.y = element_text(size=20, angle = 0),legend.position = "none")
pi.plot

narrow.pi.plot <- ggplot(all.pi,aes(x = BIN_START/1e6, y = PI, color = PI))+
  ggtitle("Chromosomal Nucleotide Diversity")+
  xlab("Genomic position (Mb)")+
  ylab(expression(pi))+
  geom_point()+
  scale_color_viridis(option = "D")+
  facet_grid(. ~ CHROM, scales = "free_x", space = "free_x", switch = "x") + theme(legend.position = "none") + geom_hline(yintercept=8.80e-4, linetype = "dashed", color = "red", size = 1)
narrow.pi.plot
ggsave(file = "Figures/narrow.pi.png", plot = narrow.pi.plot, width = 13.33, height = 7.5)

ggsave(file = "Figures/chrom_pi.png", plot = pi.plot, width = 13.33, height = 7.5)

chr1.pi.plot <- ggplot(pi.chrom1,aes(x = BIN_START/1e6, y = PI, color = PI))+
  ggtitle("Chromosome 1 Nucleotide Diversity")+
  xlab("Genomic Position (Mb)")+
  ylab(expression(pi))+
  geom_point() + scale_color_viridis(option = "D") + theme(axis.text.x = element_text(size=16, angle=0),
                                                           axis.text.y = element_text(size=12, angle=45), 
                                                           axis.title.x = element_text(size=14), 
                                                           axis.title.y = element_text(size=20, angle = 0),legend.position = "none") +
  geom_hline(yintercept = 8.80e-4, linetype = "dashed", linewidth = 2, color = "red")
chr1.pi.plot
ggsave(file = "Figures/chrom1_pi.png", plot = chr1.pi.plot, dpi = 600)

all.pi.plot <- ggplot(all.pi,aes(x = BIN_START/1e6, y = PI, color = PI))+
  ggtitle("A. mississippiensis Genome-wide Nucleotide Diversity")+
  xlab("Genomic Position (Mb)")+
  ylab(expression(pi))+
  geom_point()+
  facet_wrap(CHROM ~ ., scales = "free_x") +
  scale_color_viridis(option = "D") + theme(axis.text.x = element_text(size=16, angle=0),
                                            axis.text.y = element_text(size=12, angle=45), 
                                            axis.title.x = element_text(size=14), 
                                            axis.title.y = element_text(size=20, angle = 0),legend.position = "none")+
  geom_hline(yintercept = 8.80e-4, linetype = "dashed", linewidth = 1, color = "red")

all.pi.plot
ggsave(file = "Figures/all_pi.png", plot = all.pi.plot, dpi = 600, height = 7.5, width = 13.33)

ggplot(all.pi, aes(x = BIN_END/1e6, y = PI)) +
  geom_point() +
  facet_wrap(~ CHROM, scales = "free_x") +
  labs(title = "Pi across chromosomes",
       x = "Genomic position (Mb)",
       y = "Pi") +
  theme_claudia()


