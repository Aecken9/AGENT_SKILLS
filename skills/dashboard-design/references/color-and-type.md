# Color and type

## Color system

Define tokens once in `DESIGN.md` and Tailwind config. Never hard-code colors in components.

- **Neutrals carry the interface**: background, surface, border, text-primary, text-secondary, text-muted. Most of the screen is neutral.
- **One brand accent** for primary actions and the focus series in charts.
- **Semantic colors**: positive, negative, warning, neutral-change. Use them only for meaning (good, bad, caution, no clear change), and always pair with a sign, arrow or word.
- **Data palettes**, separate from UI colors:
  - *Categorical*: up to 8 hues, colorblind-safe, similar lightness so none dominates by accident. Okabe-Ito is a safe base. Past 8 categories, group into "Other" or use small multiples.
  - *Sequential*: one hue, light to dark, for magnitude (heatmaps).
  - *Diverging*: two hues around a meaningful midpoint (zero effect, the baseline, the target), neutral at the center.
  - *Highlight*: accent for the focus, gray for context. The most useful palette on a decision dashboard.
- **Contrast**: text 4.5:1 against its background, large text and chart marks 3:1. Check both light and dark themes.
- **Dark theme**: not inverted. Lower saturation for large fills, raise lightness of data colors so they keep contrast, use surfaces a few steps apart instead of borders.
- Never: rainbow scales, red/green as the only difference, saturated fills on large areas, gradients on data marks, transparency that changes meaning when marks overlap.

## Type

- **One family** with true tabular figures and clear numerals (1 vs l vs I, 0 vs O). Choose it on purpose and record it in `DESIGN.md`. A monospace or tabular variant for dense tables is fine.
- **Scale** (px): 12 (captions, axis labels), 13 or 14 (body, table), 16 (section titles), 20 or 24 (page title), 32 to 40 (headline numbers). Fewer sizes is better.
- **Weights**: regular and medium for most text, semibold for headline numbers and titles. No more than three weights.
- `font-variant-numeric: tabular-nums` on every number that sits in a column, tile or axis.
- Headline numbers get tighter tracking (about `-0.02em`). Small uppercase labels get looser tracking (about `0.04em`) and are rare.
- Sentence case for titles, labels and buttons.
- Body text max about 65 characters per line. Truncate long category labels with an ellipsis and show the full label on hover.

## Number formatting

One shared helper on `Intl.NumberFormat`, used everywhere:

| Kind | Format | Example |
|---|---|---|
| Currency, headline | compact, 3 significant digits | $42.1k, $1.25M |
| Currency, table | full, no cents above $1k | $42,137 |
| Percent | 1 decimal below 10%, 0 above | 3.2%, 18% |
| Delta | always signed, unit included | +$4.2k, −1.3 pts |
| Percentage-point change | "pts", never "%" | +2.1 pts |
| Ratio (ROI) | 2 decimals with "x", or a percent; pick one product-wide | 1.42x |
| Counts | compact above 10k | 12.4k units |
| Dates | absolute and unambiguous | Dec 8, 2026; weeks as "Wk of Dec 8" |

Right-align numbers in tables. Align decimal places in a column. Show "—" for missing, never 0 or blank, and explain why on hover.
