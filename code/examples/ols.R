# Synthetic teaching exercise; R base packages only. Not execution-tested.
set.seed(13579)
n <- 200
x <- rnorm(n)
y <- 1 + 0.5*x + rnorm(n)
fit <- lm(y ~ x)
summary(fit)
confint(fit)
# Association in simulated data; no causal claim for observational data.
