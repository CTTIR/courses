set.seed(2092)
dat <- data.frame(run=1:6,image=c(1,1,2,1,1,1),seed=c(3,3,3,5,3,3),
                  timezone=c(0,0,0,0,2,0),inputs=c(9,9,9,9,9,10))
simulate <- function(i) {
 set.seed(dat$seed[i])
 mean(rnorm(dat$inputs[i]))
}
values <- vapply(dat$run,simulate,numeric(1))
settings <- dat[-1]
mismatch <- rowSums(sapply(settings,function(x)x!=x[1]))
tab <- data.frame(Run=dat$run,Mismatch=mismatch,Mean=values,
                  Difference=values-values[1])
stopifnot(identical(values[1],values[2]),mismatch[3]==1)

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
needed <- c("digest")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  dat$signature <- vapply(1:nrow(settings),function(i)
   digest::digest(as.list(settings[i,]),algo="sha256"),character(1))
  stopifnot(dat$signature[1]==dat$signature[2])
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
