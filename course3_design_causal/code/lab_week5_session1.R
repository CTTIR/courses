set.seed(2031)
dat <- data.frame(id=1:18, before=rnorm(18,30,4))
dat$after <- dat$before + rnorm(18,1.3,2)
stopifnot(!anyDuplicated(dat$id))
difference <- dat$after - dat$before
paired <- t.test(difference)
unpaired <- t.test(dat$after,dat$before)
interval <- function(m) c(Estimate=unname(m$estimate[1]),
                          Low=m$conf.int[1],High=m$conf.int[2])
a <- interval(paired)
b <- interval(unpaired)
b[1] <- diff(rev(unpaired$estimate))
tab <- data.frame(Design=c("Paired","Independent"),rbind(a,b),row.names=NULL)
stopifnot(abs(a[1]-b[1])<1e-10)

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
needed <- c("infercalcR", "broom")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  fit <- infercalcR::run_inference(infercalcR::method_spec("t_means_paired"),
                                   data=data.frame(id=as.character(dat$id),x=dat$after,y=dat$before))
  check <- broom::tidy(paired)
  stopifnot(abs(infercalcR::result_data(fit)$p.value[1]-check$p.value)<1e-6)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
