set.seed(2075)
dat <- data.frame(unit=rep(1:20,each=8),reading=rep(1:8,20))
dat$x <- rep(rnorm(20),each=8)+rnorm(160,sd=.03)
dat$y <- rep(rnorm(20),each=8)+rnorm(160,sd=.03)
evaluate <- function(train,test) {
 near <- vapply(test,function(i) train[which.min(abs(dat$x[i]-dat$x[train]))],integer(1))
 sqrt(mean((dat$y[test]-dat$y[near])^2))
}
tab <- do.call(rbind,lapply(1:5,function(k) {
 rows <- which(seq_len(nrow(dat))%%5==k-1)
 groups <- which(dat$unit%%5==k-1)
 data.frame(Fold=k,Rows=evaluate(setdiff(1:160,rows),rows),
            Units=evaluate(setdiff(1:160,groups),groups))
}))
stopifnot(all(is.finite(tab$Units)))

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
needed <- c("hypermodR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  data <- hypermodR::hm_example(seed=1L)
  id <- data@observations$subject_id
  stopifnot(length(unique(id))>=3)
  train <- which(id%in%head(unique(id),2))
  test <- setdiff(seq_along(id),train)
  stopifnot(!length(intersect(id[train],id[test])))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
