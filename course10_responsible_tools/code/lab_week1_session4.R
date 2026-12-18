set.seed(2104)
dat <- data.frame(case=c("ordinary","unequal","missing","constant"),
                  a=c(5,2,NA,4),b=c(3,8,6,4),nA=c(5,2,1,5),nB=c(5,8,4,5))
valid <- complete.cases(dat)
d <- dat[valid,]
candidate <- (d$a+d$b)/2
reference <- (d$a*d$nA+d$b*d$nB)/(d$nA+d$nB)
tab <- data.frame(Case=d$case,Candidate=candidate,Reference=reference,
                  Error=abs(candidate-reference))
print(dat[!valid,])
stopifnot(tab$Error[2]>0,tab$Error[1]==0)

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
needed <- c("matrixStats")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  stopifnot(abs(matrixStats::weightedMean(c(d$a[2],d$b[2]),
              w=c(d$nA[2],d$nB[2]))-tab$Reference[2])<1e-10)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
