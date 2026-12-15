\name{smooth_motion}
\alias{smooth_motion}
\alias{fit_motion}
\title{Irregular Multivariate Trajectory Smoothing}
\description{Reconstruct noisy trajectories with missing coordinates and fit process and observation noise by maximum likelihood.}
\usage{
smooth_motion(time, y, q = 0.1, r = 1, coupling = NULL, prior = 10)
fit_motion(time, y, start = c(0.1, 1), coupling = NULL, prior = 10)
}
\arguments{
  \item{time}{Finite strictly increasing time points.}
  \item{y}{Numeric matrix with rows aligned to time. Missing coordinates use NA.}
  \item{q}{Positive acceleration variance intensity.}
  \item{r}{Positive observation variance.}
  \item{coupling}{Optional positive definite acceleration covariance multiplier.}
  \item{prior}{Positive initial variance shared by all state coordinates.}
  \item{start}{Two positive starting values for q and r.}
}
\value{The smoother returns filtered, predicted and smoothed states, their covariance arrays and log likelihood. The fitter returns q, r, the optimization status and the fitted smoother.}
\details{The latent state stacks coordinates above velocities. Integrated white acceleration gives a transition and covariance for each observed time interval.}
\examples{
set.seed(7321)
time <- c(0, 0.5, 2, 4, 5)
y <- cbind(c(1, 2, NA, 4, 5), c(2, NA, NA, 3, 4))
smooth_motion(time, y)$smoothed
}
