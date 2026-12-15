library(statesmoother)
set.seed(2607)
destination <- commandArgs(trailingOnly = TRUE)
file <- if (length(destination)) destination[1] else "docs/example.png"
png(file, width = 1440, height = 720, res = 144, bg = "#FAFBF9")
ink <- "#152E43"
teal <- "#087D77"
rust <- "#C84B27"
gold <- "#E2B040"
muted <- "#536878"
fog <- "#DDE7E8"
par(family = "sans", fg = ink, col = ink, col.lab = muted, col.axis = muted,
    mar = c(4.1, 4.8, 4.8, 1.6), las = 1, mgp = c(2.7, .65, 0), tcl = 0)
heading <- function(title, subtitle) {
  mtext(title, side = 3, line = 2.58, adj = 0, cex = 1.32, font = 2, col = ink)
  mtext(subtitle, side = 3, line = 1.06, adj = 0, cex = .91, col = muted)
}
canvas <- function(x, y, xlab, ylab, ticks = TRUE) {
  plot(x, y, type = "n", axes = FALSE, xlab = "", ylab = "")
  abline(h = axTicks(2), col = fog)
  if (ticks) axis(1)
  axis(2)
  mtext(xlab, 1, line = 2.4, cex = .94, col = muted)
  mtext(ylab, 2, line = 3.3, cex = .94, col = muted, las = 0)
}

t <- cumsum(runif(100, .05, .25))
truth <- sin(t)
y <- truth + rnorm(100, sd = .28)
y[37:52] <- NA
fit <- smooth_motion(t, matrix(y), q = .5, r = .28^2)
center <- fit$smoothed[, 1]
band <- 1.96 * sqrt(fit$smoothed_cov[1, 1,])
canvas(range(t), range(c(y, center - band, center + band), na.rm = TRUE), "Time", "Position")
heading("Uncertainty widens between measurements", "The shaded band shows a model-based 95% interval. Dots are noisy observations.")
polygon(c(t, rev(t)), c(center - band, rev(center + band)), col = "#C3E4DF", border = NA)
points(t, y, pch = 16, col = "#536878AA", cex = .65)
lines(t, center, col = teal, lwd = 2.4)
lines(t, truth, col = rust, lwd = 1.7, lty = 2)
legend("bottomright", c("Smoothed", "Truth"), col = c(teal, rust),
       lwd = 2, lty = c(1, 2), bg = "white", box.col = NA, cex = .85)
invisible(dev.off())
