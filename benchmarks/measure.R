library(statesmoother)
set.seed(4201)
for (n in c(100, 500)) {
  time <- cumsum(runif(n, .1, .3))
  truth <- cbind(sin(time), cos(time))
  y <- truth + matrix(rnorm(2 * n, sd = .3), n)
  y[sample.int(2 * n, n / 4)] <- NA
  tm <- system.time(a <- smooth_motion(time, y, q = .1, r = .09))
  print(c(n = n, seconds = unname(tm[3]), filtered = mean((a$filtered[, 1:2] - truth)^2),
          smoothed = mean((a$smoothed[, 1:2] - truth)^2)))
}
