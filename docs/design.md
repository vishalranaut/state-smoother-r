# Irregular Multivariate Trajectory Smoothing

The latent state stacks coordinates above velocities. Integrated white acceleration gives a transition and covariance for each observed time interval.

## Forward and backward passes

At the first time the state has mean zero and covariance equal to the identity times the supplied prior variance. Over an interval of duration h, position advances by h times velocity. The process covariance blocks are proportional to h cubed over three, h squared over two, and h. A shared positive definite matrix controls dependence across acceleration channels. Measurement noise is independent across coordinates.

Subset the observation matrix to finite channels. An all-missing row performs prediction only. The forward update uses a Cholesky solve and the Joseph covariance form. The Rauch-Tung-Striebel backward sweep conditions each filtered state on later observations. The likelihood routine optimizes two log variances within fixed bounds and reports convergence separately.

Storage scales with time times squared state dimension. Small time steps relative to the prior scale can cause loss of precision. The shared variance model is best used with coordinates in comparable units. It does not infer a separate noise variance for each channel.
