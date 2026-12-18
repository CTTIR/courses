set.seed(2065)
dat <- data.frame(unit=rep(1:10,each=3),field=rep(1:3,10))
dat$n <- sample(20:180,30)
dat$rate <- rep(seq(.2,.8,length.out=10),each=3)
dat$hits <- rbinom(30,dat$n,dat$rate)
tab <- aggregate(cbind(hits,n)~unit,dat,sum)
tab$Fraction <- tab$hits/tab$n
set.seed(100)
units <- replicate(1000,mean(sample(tab$Fraction,replace=TRUE)))
print(quantile(units,c(.025,.975)))
print(c(equal=mean(tab$Fraction),pooled=sum(tab$hits)/sum(tab$n)))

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
needed <- c("dplyr")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  ref <- dplyr::summarise(dplyr::group_by(dat,unit),rate=sum(hits)/sum(n))
  stopifnot(max(abs(ref$rate-tab$Fraction))<1e-10)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
