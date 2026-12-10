# Charts

Choose from the comparison the reader must make. Then make the comparison easy: shared scales, direct labels, sorted order, one highlight.

## Chart chooser

| The reader needs to see | Use | Avoid |
|---|---|---|
| A trend over time | Line. Up to ~5 series; beyond that, small multiples or highlight one and gray the rest. | Bars for long daily series, area charts that stack and hide trends |
| Actual vs counterfactual (promo effect) | Actual line solid, baseline dashed, gap shaded, uncertainty band light, promo window as a shaded vertical span with a label | Two separate charts the reader must line up |
| Cumulative effect over a promo | Cumulative incremental line with its interval band, ending in a labeled total | A single bar that hides timing (pull-forward shows as a dip after the window) |
| Ranking across categories | Horizontal bar, sorted descending, value labels at bar ends | Vertical bars with rotated labels, unsorted bars, pie |
| Effect size by segment with uncertainty | Forest plot: dot plus CI line per segment, zero line marked, sorted by effect | Bars with error whiskers (bars imply a quantity from zero) |
| How parts add up to a change | Waterfall: baseline → each driver (+/−) → actual | Stacked bars over time for a single bridge |
| Price vs volume, elasticity | Scatter with fitted curve and band, current price marked, proposed price marked | Line through unordered points |
| Distribution | Histogram; box, violin or strip plot for comparing groups | Mean alone |
| Before vs after per item | Slope chart or dumbbell | Grouped bars when there are many items |
| Two dimensions of intensity (store × week) | Heatmap with a sequential scale and a legend in units | Rainbow color scales |
| Same view across many segments | Small multiples, shared axes, consistent order | One crowded chart with 12 colors |
| Part of a whole, 2–3 parts | Single stacked bar or a donut with the total in the center | Pie with 4+ slices |
| Exact values for lookup | Table: right-aligned tabular numbers, inline bars, conditional emphasis | Chart where people need the numbers |
| Progress to a target | Bullet chart | Gauges and dials |

## Rules for every chart

- **Title states the finding**, subtitle states the measure and unit: "Margin rose in 9 of 12 regions" / "Incremental margin, $k, Oct 1 to Nov 15".
- **Direct labels** on lines (at the right end) and bars. Legends only when labels do not fit, placed next to the plot.
- **Axes**: bars start at zero. Lines may not, but show the range clearly. Units on the axis or in the subtitle. 3 to 6 ticks with round values. Light gridlines or none.
- **Order**: sort by value unless the order is meaningful (time, ordinal bands). Keep the same category order across charts on the page.
- **Color**: gray by default, one accent for the focus, semantic colors only for meaning. Same entity, same color on every chart.
- **Annotations** on time series for events that explain the data: promo windows, price changes, holidays, stockouts, data outages.
- **Uncertainty is visible**: bands on lines, intervals on points. Label the level (95% CI). Do not show a point estimate alone where the interval matters to the decision.
- **No dual axes.** Index both series to 100, or use two aligned charts.
- **Mark incomplete periods** (the current week) with a dashed segment or hatched bar.
- **Accessible**: a one-sentence text summary of the finding (`aria-label` or caption), contrast 3:1 for marks, and a "view as table" option for key charts.

## Promo and pricing patterns

- **Promo scorecard row**: promo name, dates, incremental units, incremental margin with CI, ROI with CI, pull-forward %, cannibalization %, a verdict chip (worked / no clear effect / lost money).
- **Promo calendar**: timeline of promos per category, colored by ROI verdict, click to open the promo view.
- **Price test view**: price ladder by arm, volume and margin per arm with CIs, elasticity curve, a what-if price slider showing projected margin.
- **Portfolio view**: scatter of promos by spend (x) and incremental margin (y), break-even line, size by volume, click to drill.
