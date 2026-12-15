library(statesmoother)
set.seed(107)

# Adding a fully missing row should not change inference at existing times.
x <- matrix(rnorm(12), 6, 2)
t <- c(0, 1, 3, 4, 7, 9)
a <- smooth_motion(t, x)
b <- smooth_motion(c(0, 1, 2, 3, 4, 7, 9), rbind(x[1:2,], c(NA, NA), x[3:6,]))
stopifnot(abs(a$loglik - b$loglik) < 1e-9,
          max(abs(a$smoothed - b$smoothed[-3,])) < 1e-9,
          max(abs(a$smoothed_cov - b$smoothed_cov[,, -3])) < 1e-9)
none <- smooth_motion(1:5, matrix(NA_real_, 5, 2))
stopifnot(none$loglik == 0, all(none$smoothed == 0))
