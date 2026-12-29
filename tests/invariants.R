library(statesmoother)
set.seed(721)
# Batch Gaussian conditioning for a single coordinate at two times.
obs <- c(1, 3)
K <- matrix(c(2, 2, 2, 2 + 2 * 4 + .3 * 8 / 3), 2)
ans <- smooth_motion(c(0, 2), matrix(obs, 2), .3, .2, prior = 2)
expected <- K %*% solve(K + diag(.2, 2), obs)
stopifnot(max(abs(ans$smoothed[, 1] - expected)) < 1e-9)
t <- c(0, .4, .8, 2, 4)
x <- cbind(c(1, 2, NA, 3, 4), c(NA, 2, NA, 5, 6))
a <- smooth_motion(t, x, coupling = matrix(c(1, .3, .3, 1), 2))
stopifnot(all(a$predicted[3,] == a$filtered[3,]), all(a$smoothed[5,] == a$filtered[5,]))
for (i in 1:5) {
  stopifnot(min(eigen(a$smoothed_cov[,, i])$values) > 0,
            all(diag(a$smoothed_cov[,, i]) <= diag(a$filtered_cov[,, i]) + 1e-9))
}
stopifnot(fit_motion(t, x)$fit$loglik >= smooth_motion(t, x)$loglik - 1e-6,
          inherits(try(smooth_motion(rep(1, 5), x), silent = TRUE), "try-error"))

times <- c(0, .5, 2, 4)
xy <- cbind(c(1, NA, 2, 5), c(NA, 3, -1, 0))
joint <- smooth_motion(times, xy)
for (axis in 1:2) {
  single <- smooth_motion(times, xy[, axis, drop = FALSE])
  stopifnot(max(abs(joint$smoothed[, c(axis, axis + 2)] - single$smoothed)) < 1e-9)
}
