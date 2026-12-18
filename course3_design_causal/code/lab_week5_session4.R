set.seed(2034)
dat <- data.frame(x=rnorm(35,.5,1.8), y=c(rnorm(24),rep(NA,11)))
x <- dat$x
y <- na.omit(dat$y)
compare <- function(equal) {
 t <- t.test(x,y,var.equal=equal)
 c(Difference=mean(x)-mean(y),Low=t$conf.int[1],
   High=t$conf.int[2],P=t$p.value)
}
tab <- data.frame(Method=c("Welch","Pooled"),rbind(compare(FALSE),compare(TRUE)))
stopifnot(diff(tab$Difference)==0)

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
  fit <- infercalcR::run_inference(
   infercalcR::method_spec("t_means_two_independent_welch"),x=x,y=as.numeric(y))
  external <- broom::tidy(t.test(x,y))
  stopifnot(abs(infercalcR::result_data(fit)$p.value[1]-external$p.value)<1e-6)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
