set.seed(2073)
dat <- data.frame(band=seq(450,800,10))
dat$signal <- .2+.45*exp(-((dat$band-610)/28)^2)+rnorm(36,sd=.025)
smooth <- function(k) as.numeric(stats::filter(dat$signal,rep(1/k,k),sides=2))
dat$short <- smooth(3)
dat$wide <- smooth(9)
keep <- complete.cases(dat)
tab <- data.frame(Band=dat$band[keep],Raw=dat$signal[keep],
                  Three=dat$short[keep],Nine=dat$wide[keep])
stopifnot(nrow(tab)==28)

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
needed <- c("hyperspectR", "signal")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  cube <- hyperspectR::hsi_cube(array(rep(dat$signal,each=4),c(2,2,36)),dat$band)
  out <- hyperspectR::hs_smooth(cube,window=5,poly=2)
  check <- signal::sgolayfilt(dat$signal,p=2,n=5)
  stopifnot(max(abs(out$data[1,1,]-check[3:34]))<1e-6)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
