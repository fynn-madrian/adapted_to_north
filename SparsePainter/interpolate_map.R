args <- commandArgs(trailingOnly = TRUE)
chr <- args[2]
member <- sprintf("plink.chr%s.GRCh37.map", chr)
map <- read.table(unz(args[1], member), col.names = c("chr", "id", "cm", "bp"))
sites <- scan(file("stdin"), quiet = TRUE)

cm <- approx(map$bp, map$cm, xout = sites, ties = "ordered")$y
covered <- !is.na(cm)
if (!any(covered)) stop("No SNPs fall within the genetic map")

positions <- sites[covered]
write.table(data.frame(pd = positions, gd = sprintf("%.8f", cm[covered])), file = "map.txt",
            sep = "\t", quote = FALSE, row.names = FALSE)
cat(sprintf("%s:%.0f-%.0f\n", chr, min(positions), max(positions)))
