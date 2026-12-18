set.seed(2102)
dat <- data.frame(id=sprintf("D%02d",1:12),
                  reference=c(1,1,0,1,0,0,1,1,0,1,0,0),
                  first=c(1,0,0,1,0,1,1,0,0,1,0,0),
                  second=c(1,1,1,1,0,0,1,1,0,1,1,0))
score <- function(pred) {
 gold <- dat$reference
 tp <- sum(pred==1 & gold==1)
 c(Recall=tp/sum(gold),Precision=tp/sum(pred),Errors=sum(pred!=gold))
}
tab <- data.frame(Instruction=c("First","Second"),
                  rbind(score(dat$first),score(dat$second)))
print(subset(dat,first!=second))
stopifnot(all(tab$Recall<=1))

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
needed <- c("yardstick")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  gold <- factor(dat$reference,levels=0:1)
  second <- factor(dat$second,levels=0:1)
  recall <- yardstick::sens_vec(gold,second,event_level="second")
  stopifnot(abs(recall-tab$Recall[2])<1e-10)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
