set.seed(2064)
dat <- data.frame(id=1:36,x=runif(36,0,100),y=runif(36,0,100))
D <- as.matrix(dist(dat[,c("x","y")]))
diag(D) <- Inf
dat$nearest <- apply(D,1,min)
dat$edge <- with(dat,pmin(x,y,100-x,100-y))
at <- function(r) {
 counts <- rowSums(D<=r)
 interior <- dat$edge>=r
 data.frame(Radius=r,All=mean(counts),Interior=mean(counts[interior]),
            Eligible=sum(interior))
}
tab <- do.call(rbind,lapply(seq(3,24,3),at))
stopifnot(all(is.finite(tab$Interior)))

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
needed <- c("phenoscapR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  counts <- cbind(F1=seq_len(nrow(dat)),F2=rev(seq_len(nrow(dat))))
  obj <- phenoscapR::CreateSpatialObject(counts,dat[c("x","y")])
  fit <- phenoscapR::FindNeighbours(obj,k=1)
  print(head(fit@meta_data$nn_distance))
  stopifnot(max(abs(fit@meta_data$nn_distance-dat$nearest))<1e-6)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
