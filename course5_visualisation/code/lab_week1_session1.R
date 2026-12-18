set.seed(2051)
dat <- data.frame(Item=LETTERS[1:8],Count=c(23,26,34,41,43,47,51,59))
r <- sqrt(dat$Count/pi)
wrong <- dat$Count/max(dat$Count)*max(r)
tab <- data.frame(Item=dat$Item,Target=dat$Count/max(dat$Count),
                  RadiusScale=(wrong/max(wrong))^2,AreaScale=(r/max(r))^2)
stopifnot(max(abs(tab$Target-tab$AreaScale))<1e-10)
plot(dat$Count,seq_along(r),yaxt="n",xlim=c(0,65),pch=19,
     xlab="Observed count",ylab="Item")
axis(2,at=seq_along(r),labels=dat$Item,las=1)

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
  print(ggplot2::ggplot(dat,ggplot2::aes(Item,Count,size=Count))+
   ggplot2::geom_point()+ggplot2::scale_size_area(max_size=14))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
