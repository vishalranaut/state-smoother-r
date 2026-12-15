.sym <- function(x) (x + t(x)) / 2

smooth_motion <- function(time, y, q = 0.1, r = 1, coupling = NULL, prior = 10) {
  stopifnot(is.numeric(time), length(time) > 0, all(is.finite(time)), all(diff(time) > 0),
            is.matrix(y), is.numeric(y), nrow(y) == length(time), ncol(y) > 0,
            all(is.na(y) | is.finite(y)), length(q) == 1, length(r) == 1, length(prior) == 1,
            min(q, r, prior) > 0, all(is.finite(c(q, r, prior))))
  n <- length(time)
  d <- ncol(y)
  p <- 2 * d
  if (is.null(coupling)) coupling <- diag(d)
  stopifnot(is.matrix(coupling), all(dim(coupling) == d), isSymmetric(coupling))
  invisible(chol(coupling))
  predict_mean <- filtered <- matrix(0, n, p)
  pred_cov <- cov <- array(0, c(p, p, n))
  transition <- function(h) kronecker(matrix(c(1, 0, h, 1), 2), diag(d))
  m <- numeric(p)
  V <- diag(prior, p)
  ll <- 0
  for (i in seq_len(n)) {
    if (i > 1) {
      h <- time[i] - time[i - 1]
      F <- transition(h)
      Q <- q * kronecker(matrix(c(h^3 / 3, h^2 / 2, h^2 / 2, h), 2), coupling)
      m <- drop(F %*% m)
      V <- .sym(F %*% V %*% t(F) + Q)
    }
    predict_mean[i,] <- m
    pred_cov[,, i] <- V
    seen <- which(!is.na(y[i,]))
    if (length(seen)) {
      H <- diag(p)[seen,, drop = FALSE]
      residual <- y[i, seen] - m[seen]
      S <- V[seen, seen, drop = FALSE] + diag(r, length(seen))
      U <- chol(S)
      z <- forwardsolve(t(U), residual)
      ll <- ll - (sum(z^2) + 2 * sum(log(diag(U))) + length(seen) * log(2 * pi)) / 2
      K <- V[, seen, drop = FALSE] %*% chol2inv(U)
      m <- m + drop(K %*% residual)
      A <- diag(p) - K %*% H
      V <- .sym(A %*% V %*% t(A) + r * tcrossprod(K))
    }
    filtered[i,] <- m
    cov[,, i] <- V
  }
  smoothed <- filtered
  P <- cov
  for (i in rev(seq_len(n - 1))) {
    j <- i + 1
    J <- cov[,, i] %*% t(transition(time[j] - time[i])) %*% chol2inv(chol(pred_cov[,, j]))
    smoothed[i,] <- filtered[i,] + drop(J %*% (smoothed[j,] - predict_mean[j,]))
    P[,, i] <- .sym(cov[,, i] + J %*% (P[,, j] - pred_cov[,, j]) %*% t(J))
  }
  list(filtered = filtered, smoothed = smoothed, predicted = predict_mean,
       filtered_cov = cov, smoothed_cov = P, predicted_cov = pred_cov, loglik = ll)
}

fit_motion <- function(time, y, start = c(0.1, 1), coupling = NULL, prior = 10) {
  stopifnot(length(start) == 2, all(is.finite(start)), min(start) > 0, sum(is.finite(y)) >= 3)
  run <- function(par) smooth_motion(time, y, exp(par[1]), exp(par[2]), coupling, prior)
  opt <- optim(log(start), function(par) -run(par)$loglik, method = "L-BFGS-B",
               lower = c(-16, -16), upper = c(16, 16))
  list(q = exp(opt$par[1]), r = exp(opt$par[2]), convergence = opt$convergence,
       fit = run(opt$par))
}
