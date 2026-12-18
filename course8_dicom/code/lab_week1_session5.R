set.seed(2085)
dat <- expand.grid(row=1:40,col=1:40,slice=1:5)
dat$truth <- with(dat,(row-20)^2+(col-20)^2<=(9-abs(slice-3))^2)
compare <- function(k) {
 mask <- with(dat,(row-20)^2+(col-20-k)^2<=(9-abs(slice-3))^2)
 shared <- sum(mask & dat$truth)
 data.frame(Shift=k,Volume=sum(mask)*.7*.7*2,
            Dice=2*shared/(sum(mask)+sum(dat$truth)),
            Jaccard=shared/sum(mask | dat$truth))
}
tab <- do.call(rbind,lapply(0:8,compare))
stopifnot(all(diff(tab$Volume)==0),all(diff(tab$Dice)<0))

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
  a <- sonographR::roi_rectangle(c(16,16),c(2,2,8,8))
  b <- sonographR::roi_rectangle(c(16,16),c(4,2,10,8))
  m <- sonographR::segmentation_overlap(a,b)
  stopifnot(abs(m$dice-2*m$jaccard/(1+m$jaccard))<1e-8)
  print(m)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
