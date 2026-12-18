set.seed(2061)
dat <- expand.grid(tile=1:3,object=1:12)
dat$x <- runif(nrow(dat),0,100)
dat$y <- runif(nrow(dat),0,100)
dat$intensity <- rexp(nrow(dat))
dat$key <- with(dat,paste(tile,object,sep="-"))
stopifnot(!anyDuplicated(dat$key),anyDuplicated(dat$object)>0)
shuffled <- dat[sample(nrow(dat)),]
ix <- match(dat$key,shuffled$key)
stopifnot(identical(dat$intensity,shuffled$intensity[ix]))
tab <- data.frame(Tile=1:3,
 Count=as.numeric(table(dat$tile)),
 Median=as.numeric(tapply(dat$intensity,dat$tile,median)))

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
needed <- c("cellspecR", "dplyr")
if (all(vapply(needed,requireNamespace,logical(1),quietly=TRUE))) {
  measurements <- matrix(dat$intensity,ncol=1,
                         dimnames=list(NULL,"cell:Signal:mean"))
  cells <- dplyr::transmute(dat,cell_id=key,image_id=paste0("image",tile),
               sample_id="s1",x=x,y=y,area=10)
  dictionary <- data.frame(feature_id=colnames(measurements),kind="intensity",
   marker="Signal",compartment="cell",statistic="mean",unit="a.u.",
   source_name="Signal")
  images <- data.frame(image_id=paste0("image",1:3),sample_id="s1",pixel_size=.5)
  channels <- data.frame(image_id=images$image_id,channel_index=1L,
                         channel_name="Signal",marker="Signal")
  object <- cellspecR::cs_new(cells,measurements,dictionary,images,channels)
  stopifnot(nrow(cellspecR::cs_cells(object))==36)
} else {
  message("Optional extension skipped. Packages needed: ",paste(needed,collapse=", "))
}
