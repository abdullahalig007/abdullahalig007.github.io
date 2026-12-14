# Synthetic teaching exercise; requires numpy and statsmodels. Not execution-tested.
import numpy as np
import statsmodels.api as sm
rng = np.random.default_rng(13579)
x = rng.normal(size=200)
y = 1 + 0.5*x + rng.normal(size=200)
fit = sm.OLS(y, sm.add_constant(x)).fit(cov_type="HC1")
print(fit.summary())
# Association in simulated data; no causal claim for observational data.
