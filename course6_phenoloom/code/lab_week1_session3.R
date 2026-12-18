set.seed(2063)
dat <- data.frame(id=1:120,batch=rep(c("A","B"),each=60))
dat$signal <- rnorm(120,rep(c(0,.4),each=60),sd=.75)
dat$signal[c(4,21,76)] <- NA_real_
rate <- function(cut) {
 frac <- function(b) mean(dat$signal[dat$batch==b]>cut,na.rm=TRUE)
 data.frame(Cut=cut,A=frac("A"),B=frac("B"),Missing=sum(is.na(dat$signal)))
}
tab <- do.call(rbind,lapply(seq(-1,1,.25),rate))
stopifnot(all(diff(tab$A)<=0),all(diff(tab$B)<=0))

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
needed <- c("dplyr", "ggplot2")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  rates <- dplyr::summarise(dplyr::group_by(dat,batch),
                     known=sum(!is.na(signal)),above=mean(signal>0,na.rm=TRUE))
  print(rates)
  print(ggplot2::ggplot(dat,ggplot2::aes(signal,colour=batch))+
   ggplot2::geom_density(na.rm=TRUE)+ggplot2::geom_vline(xintercept=0))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
