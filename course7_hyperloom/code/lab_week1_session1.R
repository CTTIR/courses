set.seed(2071)
dat <- expand.grid(row=1:6,column=1:8,wavelength=seq(450,750,50))
dat$signal <- with(dat,.1+row/70+column/90+sin(wavelength/90)^2/3)
cube <- array(dat$signal,c(6,8,7))
stopifnot(cube[2,3,4]==subset(dat,row==2&column==3&wavelength==600)$signal)
tab <- data.frame(Band=sort(unique(dat$wavelength)),
                  Mean=apply(cube,3,mean),Pixel=as.numeric(cube[2,3,]))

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
needed <- c("hyperloom", "hyperspectR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  print(hyperloom::hyperloom_capabilities()[c("feature","linked")])
  im <- hyperspectR::hsi_cube(cube,tab$Band)
  stopifnot(identical(as.numeric(im$data[2,3,]),tab$Pixel))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
