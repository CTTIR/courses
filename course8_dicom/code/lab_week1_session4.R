set.seed(2084)
dat <- expand.grid(row=1:40,col=1:40)
dat$mask <- with(dat,(row-20)^2+(col-20)^2<=64)
n <- sum(dat$mask)
tab <- data.frame(RowSpacing=seq(.3,1,.1),Pixels=n)
tab$Area <- n*tab$RowSpacing*.7
tab$Wrong <- n*tab$RowSpacing^2
stopifnot(abs(tab$Area[5]-tab$Wrong[5])<1e-8)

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
needed <- c("thoraximagR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  mask <- matrix(as.integer(dat$mask),40,40)
  areas <- sapply(tab$RowSpacing,function(h)
   thoraximagR::mask_area(mask,pixel_spacing=c(h,.7))$area_mm2)
  stopifnot(max(abs(areas-tab$Area))<1e-8)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
