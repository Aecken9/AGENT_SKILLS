---
name: experiment-analysis
description: "Rigorous analysis of promotions, pricing tests and A/B or geo experiments - decision and metric first, data quality checks, the right counterfactual method (randomized, diff-in-diff, synthetic control, regression), effects like pull-forward, cannibalization and halo, confidence intervals, and a short decision memo with reproducible Python. Use for promo ROI, price elasticity, lift or incrementality questions, test design and sample size, or any number a business decision will rest on."
---

# Experiment analysis

The product sells trust in numbers. A wrong number is the worst bug. Methods detail: [methods](references/methods.md).

## 1. Decision and metric first

Write before touching data, in `docs/plans/<slug>/analysis-plan.md` or the analysis notebook header:

- **Decision**: what will someone do differently depending on the answer?
- **Primary metric**, defined exactly (formula, grain, filters). Default for promos: **incremental gross margin**, not revenue. Promo ROI = (incremental gross margin − promo cost) / promo cost. Use the definitions in `GLOSSARY.md`.
- **Comparison (counterfactual)**: what would have happened without the promo or price change, and how we estimate it.
- **Unit and window**: the unit of analysis (store, SKU, customer, region) and the pre, treatment and post windows.
- **What would change the conclusion**: the effect size that matters for the decision (minimum detectable effect).

## 2. Check the data before modeling

Run and record these checks in code:

- Row counts by period and unit; missing days; duplicates on the declared grain.
- Join fan-out: row count before and after every join.
- Units and currency consistent; prices positive; returns handled; discounts not double-counted.
- Timezone and week definitions match the business calendar.
- Stockouts in the window (censored demand understates the effect); price or assortment changes in control units.
- For randomized tests: **sample ratio mismatch** check (chi-square on assignment counts).

Stop and report if a check fails badly. Do not model around broken data silently.

## 3. Pick the method

| Situation | Method |
|---|---|
| Randomized at the unit level | Difference in means or regression with pre-period covariates (CUPED) for variance reduction; cluster-robust standard errors at the randomization unit |
| Treated and untreated units, not randomized, with a pre-period | Difference-in-differences; check parallel pre-trends visually and with an event-study plot |
| Few treated units (one region, a few stores) | Synthetic control or matched markets; placebo tests on untreated units |
| No control group, only time series | Interrupted time series or a forecast baseline (seasonality, holidays, trend) with honest wide intervals; say it is weaker |
| Price elasticity | Log-log regression of quantity on price with controls and fixed effects; randomized price tests where possible |

## 4. Count the effects promos hide

- **Pull-forward**: a dip after the promo as customers stocked up. Include a post-window.
- **Cannibalization**: lost sales of substitute products in the same category.
- **Halo**: gains in complementary products or store traffic.
- **Subsidized sales**: units that would have sold at full price anyway. This is why margin, not volume, decides ROI.

Net effect = direct lift − pull-forward − cannibalization + halo, all in margin.

## 5. Estimate honestly

- Report effect sizes with **95% confidence intervals**, in business units ($, units, pts). P-values secondary.
- Pre-register the primary metric and window. No peeking at a running test and stopping on a good day, unless using a sequential method designed for it.
- Many segments means many comparisons: label segment results as exploratory or correct for multiplicity.
- Show robustness: a second method or window, with and without outliers.
- Never report more precision than the interval supports.

## 6. Reproducible code

Python by default: `polars` or `pandas`, `statsmodels`, `scipy`, `pyfixest` for fixed effects and clustered errors. One script or notebook that runs from raw inputs to the memo's numbers. Fixed random seeds. Record the data snapshot (query, date, row count). Put reusable metric code in the project's metrics module with unit tests (**tdd**).

## 7. Decision memo

Write to `docs/plans/<slug>/analysis-memo.md`, one page:

```markdown
# <Question>
## Answer (two sentences: the decision-relevant finding with its interval)
## Recommendation
## Evidence (key numbers and one chart)
## Method and assumptions
## What could make this wrong
## Data notes (sources, snapshot, checks passed)
```

Then run **second-opinion** on the method and the conclusion before anyone acts on it.
