set.seed(2062)
dat <- expand.grid(row=1:20,col=1:20)
dat$truth <- with(dat,row>=5 & row<=13 & col>=5 & col<=13)
compare <- function(s) {
 est <- with(dat,row>=5 & row<=13 & col>=5+s & col<=13+s)
 shared <- sum(est & dat$truth)
 data.frame(Shift=s,Dice=2*shared/(sum(est)+sum(dat$truth)),
            Jaccard=shared/sum(est | dat$truth),Area=sum(est)*.5^2)
}
tab <- do.call(rbind,lapply(0:6,compare))
stopifnot(max(abs(tab$Dice-2*tab$Jaccard/(1+tab$Jaccard)))<1e-10)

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
needed <- c("segmantR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  truth <- matrix(as.integer(dat$truth),20,20)
  pred <- cbind(matrix(0L,20,2),truth[,1:18])
  score <- segmantR::sg_evaluate_segmentation(segmantR::new_sg_mask(pred),
                                              segmantR::new_sg_mask(truth))
  print(score)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
