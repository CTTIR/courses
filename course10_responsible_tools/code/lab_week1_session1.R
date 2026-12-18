set.seed(2101)
dat <- data.frame(task=c("Outline","Extract","Translate","Interpret","Verify"),
                  sourceApproved=c(1,1,0,1,1),checked=c(1,0,1,0,1),
                  accountable=c(1,1,1,1,1),independent=c(1,1,1,0,0))
checks <- dat[-1]
tab <- data.frame(Task=dat$task,Checks=rowSums(checks),
 Missing=ncol(checks)-rowSums(checks),
 ReviewReady=as.integer(rowSums(checks)==ncol(checks)))
stopifnot(sum(tab$ReviewReady)==1)
print(dat[tab$ReviewReady==0,])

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
  print(dplyr::filter(tab,ReviewReady==0))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
