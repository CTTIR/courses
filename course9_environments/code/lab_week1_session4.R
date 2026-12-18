set.seed(2094)
dat <- data.frame(service=c("Notebook","Dashboard","Store","Proxy"),
                  failures=c(2,4,8,1),requests=c(300,1200,240,900),
                  oldestPatchDays=c(4,8,15,2),owner=c("A","B","A","B"))
tab <- data.frame(Service=dat$service,
                  FailPercent=100*dat$failures/dat$requests,
                  PatchDays=dat$oldestPatchDays,
                  Review=as.integer(dat$oldestPatchDays>10 |
                                    dat$failures/dat$requests>.01))
print(subset(dat,service%in%tab$Service[tab$Review==1]))
stopifnot(all(nzchar(dat$owner)))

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
needed <- c("ggplot2")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  print(ggplot2::ggplot(tab,ggplot2::aes(PatchDays,FailPercent,label=Service))+
   ggplot2::geom_text()+ggplot2::geom_hline(yintercept=1))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
