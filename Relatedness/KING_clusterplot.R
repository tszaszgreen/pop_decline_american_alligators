# KING cluster plot
## king_clusterplot.R for KING --cluster, by Wei-Min Chen and Zhennan Zhu

rm(list=ls(all=TRUE))

### Load libraries
library(igraph)

### Import data
data <- read.table(file="kingcluster.kin", header=TRUE, stringsAsFactors=FALSE)

postscript("king_clusterplot.ps", paper="letter", horizontal=T, fonts=c("serif", "Palatino"))
Inf.color <- c("purple", "red", "green", "blue", "yellow")
Inf.type <- c("Dup/MZ", "PO", "FS", "2nd", "3rd")

for(famid in unique(data$FID)){
  fam <- data[data$FID==famid & data$InfType %in% Inf.type,][,c(2,3,4,5,15)]
  id <- unique(mapply(c, fam[,c(1,3)], fam[,c(2,4)]))
  for(i in 1:5) fam[fam$InfType==Inf.type[i],5] <- i
  g <- graph_from_data_frame(d=fam, vertices=id[,1], directed=FALSE)
  plot(g, edge.width=1.5, vertex.size=4, vertex.color=NA, vertex.label.cex=0.5,
    edge.color=Inf.color[as.numeric(fam$InfType)], layout=layout_with_fr(g,grid="nogrid"), asp=0,
    vertex.shape=c("none","square","circle")[1+as.numeric(id[,2])])
  legend("bottomright", Inf.type, lty=1, col=Inf.color, text.col=Inf.color, pt.cex=2, cex=0.8, bty="n")
}
  
dev.off()
rm(list=ls(all=TRUE))
