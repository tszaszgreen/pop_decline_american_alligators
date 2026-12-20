### PCA Analysis

### Load libraries
library(ggplot2)
library(ggrepel)
library(dplyr)
library(viridis)
library(patchwork)
library(readxl)
library(vegan)

### Import data
evec <- read_excel("PCA/gator_PCA.xlsx", sheet = "eigenvec", col_names = FALSE)
eval <- read_excel("PCA/gator_PCA.xlsx", sheet = "eigenval", col_names = TRUE)
metadata <- read_excel("PCA/gator_PCA.xlsx", sheet = "metadata", col_names = TRUE)

### Process data
# Add headers to eigenvec
pca <- as.data.frame(evec)
names(pca) <- c("FID", "IID", paste0("PC", seq_len(ncol(pca) - 2))
)

eigenvalues <- as.data.frame(eval)

# Add location metadata to eigenvectors as factors
meta <- as.data.frame(metadata)

overlap <- c(
  IID = sum(pca$IID %in% metadata$ID),
  FID = sum(pca$FID %in% metadata$ID)
)

keep <- names(which.max(overlap))
pca <- left_join(pca, meta, by = setNames("ID", keep))

pca$Watershed <- factor(
  pca$RiverBasin,
  levels = unique(metadata$RiverBasin)
)

pca$Family <- factor(
  pca$Family_3Degree,
  levels = unique(pca$Family_3Degree)
)


### Plot PCA
pc12 <- ggplot(pca,aes(x = PC1,y = PC2 ,color = Group)) +
    geom_hline(
      yintercept = 0,
      color = "grey80",
      linewidth = 0.3
    ) +
      geom_vline(
      xintercept = 0,
      color = "grey80",
      linewidth = 0.3
    ) +
      geom_point(
      size = 3.5,
      alpha = 0.9
    ) +
      #geom_text_repel(
     # aes(label = IID),
     # size = 3,
    # max.overlaps = Inf,
     # box.padding = 0.4,
    #  point.padding = 0.25,
     # show.legend = FALSE,
    #  seed = 123
    #) +
      scale_color_viridis_d(
      option = "turbo",
      end = 0.9,
      name = "Sample location"
    ) +
      labs(
      x = "PC1",
      y = "PC2"
    ) +
     theme_classic(
      base_size = 12
    ) +
      theme(
      axis.title = element_text(
        face = "bold",
        size = 12
      ),
      axis.text = element_text(
        color = "black",
        size = 10
      ),
        legend.title = element_text(
        face = "bold",
        size = 10
      ),
        legend.text = element_text(
        size = 9
      ),
        panel.border = element_rect(
        color = "black",
        fill = NA,
        linewidth = 0.4
      ),
        axis.ticks = element_line(
        color = "black",
        linewidth = 0.4
      ),
      plot.margin = margin(8, 12, 8, 8)
    )

pc12

# PCA 1 and 3

pc13 <- ggplot(pca,aes(x = PC1,y = PC3 ,color = Group)) +
  geom_hline(
    yintercept = 0,
    color = "grey80",
    linewidth = 0.3
  ) +
  geom_vline(
    xintercept = 0,
    color = "grey80",
    linewidth = 0.3
  ) +
  geom_point(
    size = 3.5,
    alpha = 0.9
  ) +
  #geom_text_repel(
  # aes(label = IID),
  # size = 3,
  # max.overlaps = Inf,
  # box.padding = 0.4,
  #  point.padding = 0.25,
  # show.legend = FALSE,
  #  seed = 123
  #) +
  scale_color_viridis_d(
    option = "turbo",
    end = 0.9,
    name = "Sample location"
  ) +
  labs(
    x = "PC1",
    y = "PC3"
  ) +
  theme_classic(
    base_size = 12
  ) +
  theme(
    axis.title = element_text(
      face = "bold",
      size = 12
    ),
    
    axis.text = element_text(
      color = "black",
      size = 10
    ),
    legend.title = element_text(
      face = "bold",
      size = 10
    ),
    legend.text = element_text(
      size = 9
    ),
    panel.border = element_rect(
      color = "black",
      fill = NA,
      linewidth = 0.4
    ),
    axis.ticks = element_line(
      color = "black",
      linewidth = 0.4
    ),
    plot.margin = margin(8, 12, 8, 8)
  )

pc13

# PCA 2 and 3

pc23 <- ggplot(pca,aes(x = PC2,y = PC3 ,color = Group)) +
  geom_hline(
    yintercept = 0,
    color = "grey80",
    linewidth = 0.3
  ) +
  geom_vline(
    xintercept = 0,
    color = "grey80",
    linewidth = 0.3
  ) +
  geom_point(
    size = 3.5,
    alpha = 0.9
  ) +
  #geom_text_repel(
  # aes(label = IID),
  # size = 3,
  # max.overlaps = Inf,
  # box.padding = 0.4,
  #  point.padding = 0.25,
  # show.legend = FALSE,
  #  seed = 123
  #) +
  scale_color_viridis_d(
    option = "turbo",
    end = 0.9,
    name = "Sample location"
  ) +
  labs(
    x = "PC2",
    y = "PC3"
  ) +
  theme_classic(
    base_size = 12
  ) +
  theme(
    axis.title = element_text(
      face = "bold",
      size = 12
    ),
    
    axis.text = element_text(
      color = "black",
      size = 10
    ),
    legend.title = element_text(
      face = "bold",
      size = 10
    ),
    legend.text = element_text(
      size = 9
    ),
    panel.border = element_rect(
      color = "black",
      fill = NA,
      linewidth = 0.4
    ),
    axis.ticks = element_line(
      color = "black",
      linewidth = 0.4
    ),
    plot.margin = margin(8, 12, 8, 8)
  )

pc23

### Plotting PC against latitude and longitude

# PC1 vs latitude
p_lat <- ggplot(pca,aes(x = Latitude, y = PC1)) +
  geom_point(size = 3) +
    geom_text_repel(
    aes(label = IID),
    size = 3
  ) +
    geom_smooth(
    method = "lm",
    se = TRUE
  ) +
    theme_classic(base_size = 12) +
    labs(
    x = "Latitude",
    y = "PC1",
    title = "PC1 vs. latitude"
  )

# PC1 vs longitude
p_lon <- ggplot(pca,aes(x = Longitude, y = PC1)) +
  geom_point(size = 3) +
    geom_text_repel(
    aes(label = IID),
    size = 3
  ) +
    geom_smooth(
    method = "lm",
    se = TRUE
  ) +
    theme_classic(base_size = 12) +
    labs(
    x = "Longitude",
    y = "PC1",
    title = "PC1 vs. longitude"
  )

p_lat
p_lon

### Statistical testing

cor.test(
  pca$PC1,
  pca$Latitude,
  method = "spearman",
  exact = FALSE
)

cor.test(
  pca$PC1,
  pca$Longitude,
  method = "spearman",
  exact = FALSE
)

pca$Latitude_z <- as.numeric(scale(pca$Latitude))
pca$Longitude_z <- as.numeric(scale(pca$Longitude))

rda_model <- rda(
  pca[, c("PC1", "PC2", "PC3")] ~
    Latitude_z + Longitude_z,
  data = pca
)

# Overall spatial association
anova(
  rda_model,
  permutations = 9999
)

anova(rda_model, by = "margin", permutations = 9999)

# Variance explained
RsquareAdj(rda_model)

variance_explained <- eigenvalues / sum(eigenvalues) * 100
