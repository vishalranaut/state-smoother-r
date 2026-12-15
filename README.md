# state-smoother-r

Reconstruct noisy trajectories with missing coordinates and fit process and observation noise by maximum likelihood.

The latent state stacks coordinates above velocities. Integrated white acceleration gives a transition and covariance for each observed time interval.

![Uncertainty widens between measurements](docs/example.png)

## How much can later measurements improve a trajectory?

On 500 irregular time points the mean squared position error was 0.0901 for the forward filter and 0.0240 for the smoother. Smoothing uses future observations and so is appropriate for retrospective reconstruction.

This result comes from the seeded synthetic benchmark on R 4.5.0. The chart uses a separate reproducible demonstration.

## Try it locally

Use R 4.2 or later with PNG graphics support. All computations use packages bundled with R. From the repository root, run the following commands.

```sh
R CMD INSTALL .
Rscript --vanilla examples/demo.R
Rscript --vanilla examples/figure.R
```

```r
library(statesmoother)
set.seed(7321)
time <- c(0, 0.5, 2, 4, 5)
y <- cbind(c(1, 2, NA, 4, 5), c(2, NA, NA, 3, 4))
smooth_motion(time, y)$smoothed
```

The smoother returns filtered, predicted and smoothed states, their covariance arrays and log likelihood. The fitter returns q, r, the optimization status and the fitted smoother.

## API

- `smooth_motion(time, y, q = 0.1, r = 1, coupling = NULL, prior = 10)`
- `fit_motion(time, y, start = c(0.1, 1), coupling = NULL, prior = 10)`

See [implementation notes](docs/design.md) for assumptions, costs and limitations. The [reference manual source](man/smooth_motion.Rd) documents each argument.

## Verification evidence

A direct batch Gaussian calculation checks the two-time solution. Inserting a time with no measurements must preserve the likelihood and all smoothed states at original times. See [property tests](tests/properties.R).

## Reproduce the checks

```sh
bash verify.sh
```

The script builds the source archive, checks it in a temporary directory, runs the example, and executes the [benchmark](benchmarks/measure.R). Numerical checks live in [tests/invariants.R](tests/invariants.R). Timings depend on the R build, hardware and system load.

Licensed under [Apache 2.0](LICENSE).
