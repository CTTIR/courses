set.seed(2032)
dat <- expand.grid(Effect=c(.3,.4,.5,.6),Target=c(.8,.9))
solve_n <- function(d,target) {
 n <- ceiling(power.t.test(delta=d,sd=1,power=target,
    sig.level=.05,type="two.sample",strict=TRUE)$n)
 power_at <- function(k) power.t.test(n=k,delta=d,sd=1,
    sig.level=.05,type="two.sample",strict=TRUE)$power
 stopifnot(power_at(n)>=target,power_at(n-1)<target)
 c(PerArm=n,Total=2*n,Achieved=power_at(n))
}
numbers <- t(mapply(solve_n,dat$Effect,dat$Target))
tab <- data.frame(Scenario=paste(dat$Effect,dat$Target,sep="/"),numbers)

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
needed <- c("inferguidR", "pwr")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  spec <- inferguidR::analysis_spec("t_means_two_independent","a_priori",
   inputs=list(alpha=.05,power=.8,d=.5,allocation_ratio=1),
   options=list(tails="two"))
  plan <- inferguidR::solve_design(spec)
  stopifnot(plan$status$code=="ok")
  n <- plan$solved$n_total/2
  external <- pwr::pwr.t.test(n=n,d=.5,type="two.sample")
  stopifnot(n==tab$PerArm[3],abs(external$power-plan$achieved$power)<1e-5)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
