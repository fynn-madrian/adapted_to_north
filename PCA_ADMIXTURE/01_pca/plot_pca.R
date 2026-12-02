args <- commandArgs(trailingOnly = TRUE)
panel <- args[1]
targets <- readLines(args[2])
fam <- read.table(paste0(panel, ".fam"), colClasses = "character")
meta <- read.delim("/gorilla/proj/northadapt/data/target/target_cohorts.tsv")
ids <- fam$V2
group <- rep("Reference", length(ids))
is_target <- ids %in% targets
group[is_target] <- meta$group[match(ids[is_target], meta$sample_id)]
stopifnot(!anyNA(group))
group <- factor(group)
title <- if (basename(panel) == "joint") "Joint target–reference" else "Target-only"

scores <- read.table(paste0(panel, ".eigenvec"), colClasses = c("character", "character", rep("numeric", 10)))
stopifnot(identical(ids, scores$V2))
colours <- hcl.colors(nlevels(group), "Dark 3")
png(paste0(panel, "_pca.png"), width = 1400, height = 770, res = 120)
layout(rbind(c(1, 2), c(3, 3)), heights = c(9, 1))
par(oma = c(0, 0, 3, 0), mar = c(4, 4, 1, 1))
plot(scores$V3, scores$V4, col = colours[group], pch = 19, xlab = "PC1", ylab = "PC2")
plot(scores$V3, scores$V5, col = colours[group], pch = 19, xlab = "PC1", ylab = "PC3")
par(mar = rep(0, 4))
plot.new()
legend("center", levels(group), col = colours, pch = 19, horiz = TRUE, bty = "n")
snps <- length(readLines(paste0(panel, ".bim")))
mtext(sprintf("%s PCA · %s SNPs", title, format(snps, big.mark = ",")),
      side = 3, outer = TRUE, line = 1, font = 2)
dev.off()
