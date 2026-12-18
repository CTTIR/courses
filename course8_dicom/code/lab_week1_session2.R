set.seed(2082)
dat <- data.frame(row=0:8,column=seq(0,16,2),slice=0:8)
origin <- c(10,30,-5)
along_row <- c(0,1,0)
along_column <- c(-1,0,0)
normal <- c(0,0,1)
world <- t(apply(dat,1,function(v)
 origin+along_row*v[2]*.8+along_column*v[1]*.5+normal*v[3]*2))
tab <- data.frame(Index=1:nrow(dat),X=world[,1],Y=world[,2],Z=world[,3])
stopifnot(all(world[1,]==origin),all(diff(tab$Z)==2))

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
needed <- c("sonographR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  v <- sonographR::sono_volume(array(0,c(3,4,5)),c(1,2,3))
  p <- sonographR::voxel_to_world(v,rbind(c(1,1,1),c(3,4,5)))
  print(p)
  stopifnot(all(is.finite(p)))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
