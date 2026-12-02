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

k <- as.integer(args[3])
q <- as.matrix(read.table(sprintf("%s.%d.Q", basename(panel), k)))
stopifnot(nrow(q) == nrow(fam), ncol(q) == k)
ends <- cumsum(table(group))
centres <- (c(0, head(ends, -1)) + ends) / 2
png(paste0(basename(panel), "_admixture.png"), width = 1400, height = 470, res = 120)
par(mar = c(3, 2, 3, 1))
barplot(t(q[order(group), , drop = FALSE]), space = 0, border = NA, axes = FALSE,
        ylim = c(0, 1), col = hcl.colors(k, "Set 2"),
        main = sprintf("%s ADMIXTURE · K = %d", title, k))
abline(v = head(ends, -1), col = "white")
mtext(levels(group), side = 1, at = centres, line = .5)
dev.off()
