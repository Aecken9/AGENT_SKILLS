---
name: dashboard-design
description: "Design and build world-class interactive dashboards and data views for decision-making: start from the decision, set a five-second hierarchy, choose the right chart for each comparison, encode uncertainty, design filters, drill-downs, what-if controls and transitions, and avoid dashboard slop. Includes steering verbs (polish, quieter, bolder, distill, typeset, layout, colorize, harden). Use whenever building, redesigning or reviewing a dashboard, KPI view, chart, report page, analytics UI or data table, in Next.js, React, Tailwind or plain HTML."
---

# Dashboard design

A dashboard is a decision tool, not a chart collection. Every pixel answers "what should I do?" or gets out of the way. The bar: a buyer opens it and in five seconds knows whether the promo worked, by how much, and how sure we are; in thirty seconds knows why; in two minutes can test a different decision.

Read `PRODUCT.md` and `DESIGN.md` first. Load the references when you reach that step:
[charts](references/charts.md) · [color and type](references/color-and-type.md) · [interaction and motion](references/interaction-and-motion.md)

## 1. Shape it in words before code

Write this into the spec or `.agent-work/shape-<view>.md`:

```
View: <name>     Reader: <role>     Cadence: <daily glance | weekly review | investigation>
Decision it supports: <the action someone takes>
Five-second question: <the one question the top answers>
Comparison that gives numbers meaning: <vs baseline | vs target | vs control | vs last period>
Layers:
  1. Answer: <headline metric(s) with delta, comparison, confidence>
  2. Drivers: <what explains the answer: breakdown by store, SKU, segment, week>
  3. Detail: <table or drill-down for verification>
Controls: <filters, date range, what-if inputs> and their defaults
States: loading, empty, partial data, error, stale data
```

If you cannot fill "Decision it supports", stop and run **frame** in dashboard mode.

## 2. Layout and hierarchy

- **Top-left is the answer.** One to four headline numbers, never more. Each has: value, unit, delta vs the named comparison, direction color, and confidence where it is an estimate.
- **Read order follows reasoning**: answer → drivers → detail, top to bottom. Group by question, not by chart type.
- **One hero visual per view**, larger than the rest, showing the core comparison (actual vs baseline over time, for a promo). Supporting charts are smaller and consistent in size.
- **12-column grid**, consistent gutters (16 or 24 px), cards aligned to shared edges. Equal heights in a row.
- **Density is fine; clutter is not.** Professionals want information. Remove borders, backgrounds and gridlines before removing data. Prefer whitespace and alignment to boxes.
- **Filters live in one place**: a sticky bar at the top, showing active filters as removable chips and the data freshness ("Data through Dec 8, 06:00").
- **Every view works at 1440 and 1024.** At 390 it degrades to the answer layer plus a stacked list; don't cram desktop charts onto a phone.

## 3. Headline numbers (KPI tiles)

```
Incremental margin                      ← label, sentence case, with unit if not in value
$42.1k                                  ← value: large, tabular figures, sensible precision
▲ $18k–$66k vs baseline · 95% CI        ← comparison always named; interval for estimates
[sparkline of the trend]                ← optional, same time window as the page
```

- A number without a comparison is decoration. Always name what it is compared to.
- Precision matches certainty: `$42.1k`, not `$42,137.48`; `+3.2%`, not `+3.2174%`.
- Color the delta by **goodness**, not sign (a cost going down is good). Pair color with an arrow or sign for colorblind readers.
- Statistically unclear results look unclear: gray delta, "not significant" text, or a wide interval shown. Never color a noise-level change green.

## 4. Charts

Pick the chart from the comparison, not from variety. Full table in [charts](references/charts.md). The short version:

| Comparison | Chart |
|---|---|
| Change over time | Line (area only for a single cumulative series) |
| Actual vs baseline/counterfactual over time | Line plus dashed baseline, shaded gap, shaded uncertainty band, promo window marked |
| Ranking or category comparison | Horizontal bar, sorted, labeled directly |
| Contribution to a total change | Waterfall |
| Effect with uncertainty by segment | Dot with confidence interval (forest plot) |
| Distribution | Histogram, or box/strip for groups |
| Relationship (price vs volume) | Scatter, with fitted curve where it matters |
| Same chart across many segments | Small multiples with a shared scale |
| Part to whole, 2 or 3 parts | Stacked bar. Pie or donut only for 2 or 3 slices, never more. |
| Exact values for lookup | Table with right-aligned tabular numbers, inline bars or sparklines |

Rules: label directly instead of legends where possible; start bar axes at zero; never use dual y-axes (use two charts); sort categories by value unless the order is natural (time, size bands); annotate events (promo start and end, price change) on time series; show the units on axes; at most 5 to 7 colors in one chart, highlight one and gray the rest.

## 5. Interaction that earns its place

Details and the library choice in [interaction and motion](references/interaction-and-motion.md).

- **Filters** change every chart on the page, live, with state in the URL so views can be shared and reloaded.
- **Hover** shows exact values, the comparison, and the definition. Tooltips follow the cursor on time series with a vertical guide.
- **Click to drill or cross-filter**: clicking a store bar filters the rest of the page to that store. Show the active cross-filter as a chip.
- **What-if controls** make a decision tool "intriguing": a price or discount slider that redraws the projected volume and margin, with the uncertainty band. Debounce, and show the current vs proposed values side by side.
- **Brush to zoom** on long time series.
- **Linked definitions**: an info icon or hover on every metric label shows its formula from `GLOSSARY.md`.
- **Export**: CSV of the current table, PNG of a chart. Optional, but expected in professional tools.

Never: interaction for its own sake, hover-only information on touch, controls that reset the page, animations that delay reading.

## 6. States

Design all of them, with real copy: loading (skeletons sized like the final content, no layout shift), empty ("No promos match these filters" plus a way out), partial data (mark incomplete periods with a hatched or dashed segment), error (what failed, retry), stale data (freshness stamp turns amber past its expected refresh).

## 7. Dashboard slop: never ship these

Gradient or glassmorphism KPI cards. Icon tiles above every metric. Rainbow or default library palettes. Pie or donut with more than three slices. 3D anything. Dual y-axes. Truncated bar axes. Legends far from the data. Every chart the same size in a uniform grid. More than four headline numbers. Unlabeled deltas ("+12%" vs what?). False precision. Green for noise. Lorem ipsum or perfectly smooth fake data. Purple-to-blue gradients. Emoji in labels. Gridlines heavier than the data. Charts without units. Spinners where skeletons belong. Centered body text. Chart titles that name the chart ("Bar chart of sales") instead of the finding ("Margin rose in 9 of 12 regions").

## 8. Build

- Use the project's components and tokens (`DESIGN.md`). Default stack if none: shadcn/ui on Tailwind for UI, TanStack Table for tables, and one chart library for the whole product (see the interaction reference for the choice).
- Format numbers with one shared helper on `Intl.NumberFormat` (compact currency, percent, signed deltas). Use `font-variant-numeric: tabular-nums` everywhere numbers align.
- Compute metrics server-side or in `lib/metrics`, never inside components. Components receive ready data.
- Use realistic data from day one: real column names, plausible noise, gaps, an outlier, a week with zero sales.
- Check it in the browser at 1440, 1024 and 390 with `playwright-cli`, then run **design-review**.

## Steering verbs

When the user (or a review) asks for one of these, apply only that move, to the named target:

| Verb | Move |
|---|---|
| polish | Final pass: alignment, spacing rhythm, number formats, label wording, focus states, hover states, transitions. |
| quieter | Remove borders, backgrounds, colors and gridlines until only the data and one accent remain. |
| bolder | Raise contrast of hierarchy: bigger hero, stronger headline numbers, one confident accent color. |
| distill | Remove charts, tiles and controls that do not serve the decision. Merge duplicates. |
| typeset | Fix type scale, weights, tabular numbers, label case, line length, truncation. |
| layout | Fix grid, alignment, grouping, read order, spacing rhythm. |
| colorize | Apply a deliberate palette: neutral base, one accent, semantic colors, data palette from `DESIGN.md`. |
| harden | Empty, loading, error, partial and stale states; long labels; huge and tiny numbers; zero and negative values; many categories. |
| animate | Hand off to **motion**. |
