set.seed(2072)
dat <- data.frame(Band=seq(450,800,25),Dark=12,White=202)
dat$Raw <- round(80+25*sin(dat$Band/80))
dat$White[5] <- 13
span <- dat$White-dat$Dark
raw_ratio <- (dat$Raw-dat$Dark)/span
dat$valid <- span>=20
tab <- data.frame(Band=dat$Band[dat$valid],Raw=dat$Raw[dat$valid],
                  Ratio=raw_ratio[dat$valid],Span=span[dat$valid])
stopifnot(nrow(tab)==nrow(dat)-1)
print(dat[!dat$valid,])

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
needed <- c("hyperspectR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  x <- dat[dat$valid,]
  build <- function(v) hyperspectR::hsi_cube(
   array(rep(v,each=9),c(3,3,length(v))),x$Band)
  result <- hyperspectR::hs_calibrate(build(x$Raw),build(x$Dark),build(x$White))
  stopifnot(max(abs(result$data[1,1,]-tab$Ratio))<1e-6)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
