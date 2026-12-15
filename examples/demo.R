library(statesmoother)
set.seed(7321)
time <- c(0, 0.5, 2, 4, 5)
y <- cbind(c(1, 2, NA, 4, 5), c(2, NA, NA, 3, 4))
smooth_motion(time, y)$smoothed
