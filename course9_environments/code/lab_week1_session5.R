set.seed(2095)
dat <- data.frame(file=c("data","config","report"),rows=c(70,4,12))
trial <- function(size) {
 root <- tempfile()
 dir.create(root)
 on.exit(unlink(root,recursive=TRUE))
 original <- file.path(root,"original")
 restored <- file.path(root,"restored")
 writeLines(paste("row",seq_len(size)),original)
 stopifnot(file.copy(original,restored))
 same <- function() identical(readBin(original,"raw",n=10000),
                               readBin(restored,"raw",n=10000))
 a <- same()
 writeLines("incomplete",restored)
 c(Full=as.integer(a),Partial=as.integer(same()))
}
tab <- data.frame(File=dat$file,t(vapply(dat$rows,trial,numeric(2))))
stopifnot(all(tab$Full==1),all(tab$Partial==0))

stopifnot(nrow(tab)>1,all(is.finite(as.matrix(tab[-1]))))
print(tab,row.names=FALSE,digits=5)

write.csv(dat, "data.csv", row.names = FALSE)
write.csv(tab, "table.csv", row.names = FALSE)
draw_panels <- function(t) {
  cols <- c("#006F73", "#9B4431", "#494E9D", "#764170")
  old <- par(mfrow = c(ncol(t) - 1, 1), mar = c(3, 5, 2, 1),
             las = 1, fg = "#21434A", col.axis = "#21434A")
  on.exit(par(old))
  rows <- seq_len(nrow(t))
  ticks <- unique(round(seq(1, nrow(t), length.out = min(7, nrow(t)))))
  for (j in seq_len(ncol(t) - 1)) {
    y <- t[[j + 1]]
    plot(rows, y, type = "n", xlab = "", ylab = "", xaxt = "n",
         bty = "n", ylim = range(c(0, y)))
    abline(h = axTicks(2), col = "#DFE9E9")
    axis(1, at = ticks, labels = t[[1]][ticks], tick = FALSE)
    segments(rows, 0, rows, y, col = cols[j], lwd = 2)
    points(rows, y, pch = 19, cex = 1.3, col = cols[j])
    title(main = names(t)[j + 1], adj = 0, col.main = cols[j])
  }
}
png("figure.png", width = 1120, height = 340 * (ncol(tab) - 1),
    res = 130, bg = "white")
draw_panels(tab)
dev.off()

# Optional cross-check or extension in a separate package environment.
needed <- c("digest")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  hash <- function(file) digest::digest(file=file,algo="sha256")
  files <- c("data.csv","table.csv","figure.png")
  manifest <- setNames(vapply(files,hash,character(1)), files)
  print(manifest)
  copy <- tempfile()
  stopifnot(file.copy(files[1],copy),hash(copy)==manifest[1])
  writeLines("incomplete",copy)
  stopifnot(hash(copy)!=manifest[1])
  unlink(copy)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
