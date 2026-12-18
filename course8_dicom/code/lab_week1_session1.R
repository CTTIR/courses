set.seed(2081)
dat <- data.frame(file=c("c","a","b","d","e"),series=c(rep("S1",4),"S2"),
                  z=c(6,0,3,3,0),rows=c(64,64,64,64,32),cols=64)
series <- subset(dat,series=="S1")
series <- series[order(series$z),]
stopifnot(length(unique(series$rows))==1)
tab <- data.frame(File=series$file,Position=series$z,
                  Repeated=as.integer(duplicated(series$z)),
                  Rows=series$rows)
print(series[duplicated(series$z),])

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
needed <- c("fracimagR", "thoraximagR")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  read_header <- function(pkg,code) {
   f <- system.file("extdata","dicom",code,"ses-01","IM0001.dcm",package=pkg)
   stopifnot(file.exists(f))
   h <- getExportedValue(pkg,"read_dicom_header")(f)
   subset(h,keyword%in%c("Rows","Columns","PixelSpacing"),select=c(tag,keyword,vr))
  }
  print(read_header("fracimagR","FRX001"))
  print(read_header("thoraximagR","THX001"))
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
