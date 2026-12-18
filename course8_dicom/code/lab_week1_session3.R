set.seed(2083)
dat <- data.frame(raw=seq(0,2400,by=100))
dat$value <- dat$raw*1-1024
window <- function(x,center,width) {
 stopifnot(width>1)
 pmin(1,pmax(0,(x-(center-.5))/(width-1)+.5))
}
tab <- data.frame(Stored=dat$raw,Units=dat$value,
 Narrow=window(dat$value,40,400),Wide=window(dat$value,350,1600))
stopifnot(all(tab$Narrow>=0 & tab$Narrow<=1))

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
needed <- c("ggplot2")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  print(ggplot2::ggplot(tab,ggplot2::aes(Units,Narrow))+
   ggplot2::geom_line()+ggplot2::geom_line(ggplot2::aes(y=Wide),linetype=2))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
