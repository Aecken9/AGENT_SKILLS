# Methods

Short, practical recipes. Check assumptions every time; say which ones you could not check.

## Sample size and duration (test design)

For a difference in means with two equal arms, per-arm n ≈ 2 · (z₁₋α/₂ + z₁₋β)² · σ² / MDE². With α = 0.05 and 80% power, (1.96 + 0.84)² ≈ 7.85, so n ≈ 15.7 · σ² / MDE².

```python
from statsmodels.stats.power import TTestIndPower
n_per_arm = TTestIndPower().solve_power(effect_size=mde / sd, alpha=0.05, power=0.8)
```

- When randomizing stores or regions, the effective sample is the number of clusters, not transactions. Inflate by the design effect 1 + (m − 1)·ICC, where m is observations per cluster.
- Run whole weeks (weekly seasonality); at least two full cycles where possible. Avoid holiday weeks unless the question is about them.
- Variance reduction with a pre-period covariate (CUPED) can cut the needed sample substantially; plan it in.

## Sample ratio mismatch

```python
from scipy.stats import chisquare
chisquare([n_treat, n_ctrl], f_exp=[total * p_treat, total * (1 - p_treat)])  # p < 0.001: stop and investigate assignment
```

## Randomized: regression with CUPED and clustered errors

```python
import statsmodels.formula.api as smf
theta = df["y_pre"].cov(df["y"]) / df["y_pre"].var()
df["y_cuped"] = df["y"] - theta * (df["y_pre"] - df["y_pre"].mean())
m = smf.ols("y_cuped ~ treat", data=df).fit(cov_type="cluster", cov_kwds={"groups": df["store_id"]})
effect, ci = m.params["treat"], m.conf_int().loc["treat"]
```

## Difference-in-differences

Panel of unit × period with `treated` (unit is ever treated) and `post` (period is in or after the promo).

```python
import pyfixest as pf
fit = pf.feols("y ~ treated:post | unit + period", data=panel, vcov={"CRV1": "unit"})
```

- **Parallel trends**: plot treated vs control means over the pre-period; run an event study (`y ~ i(rel_period, treated, ref=-1) | unit + period`) and check pre-period coefficients sit near zero.
- Staggered start dates across units: use an estimator built for staggered adoption (for example `pf.event_study` or Callaway-Sant'Anna), not plain two-way fixed effects.
- Include a post-window to measure pull-forward.

## Few treated units: synthetic control

Build a weighted combination of control units that matches the treated unit's pre-period path (weights non-negative, summing to 1). Effect = treated − synthetic in the treatment window. Inference by placebo: rerun with each control unit as if treated; the real effect should be extreme in that distribution. Report pre-period fit (RMSE); a poor fit means a weak estimate.

## Time-series baseline (no control group)

Fit on pre-period only: trend + weekly and yearly seasonality + holiday flags (+ price as a regressor). Forecast the promo and post windows; effect = actual − forecast. Use prediction intervals, not confidence intervals of the mean. Backtest on past non-promo windows to show the baseline is unbiased. State clearly that this is weaker than a controlled design.

## Price elasticity

```python
fit = pf.feols("np.log(qty) ~ np.log(price) + promo_flag | sku + store + week", data=d, vcov={"CRV1": "store"})
elasticity = fit.coef()["np.log(price)"]
```

- Own-price elasticity is usually negative; |e| > 1 means elastic.
- Price is often endogenous (set in response to demand). Randomized price tests or clean exogenous changes beat observational fits.
- Margin-optimal price for constant elasticity e < −1 and unit cost c: p* = c · e / (1 + e). Treat it as a direction, check it against the tested range, and never extrapolate far outside it.

## Promo ROI with uncertainty

Incremental margin and its CI come from the model. Promo cost is usually known. ROI = (incremental margin − cost) / cost. For the interval, bootstrap by resampling clusters (stores), recomputing the full pipeline each time, 1,000+ draws, percentile interval.

## Multiple comparisons

Many segments or metrics: control the false discovery rate (`statsmodels.stats.multitest.multipletests(p, method="fdr_bh")`), or present segment results as exploratory with that label.

## Common traps

- Comparing promo weeks to the weeks just before, which are often depressed by anticipation or inflated by seasonality.
- Selecting stores for a promo because they were doing badly (regression to the mean looks like lift).
- Measuring units or revenue instead of margin.
- Ignoring stockouts during the promo.
- Analysts choosing the window after seeing the data.
