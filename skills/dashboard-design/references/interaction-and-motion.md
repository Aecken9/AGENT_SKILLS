# Interaction and motion

## Chart library: pick one for the product

| Library | Pick when | Notes |
|---|---|---|
| ECharts (`echarts-for-react` or direct) | Default for an interactive decision product: cross-filtering, brush and zoom, large data, many chart types, canvas performance | Theme it fully from `DESIGN.md` tokens; the defaults look generic |
| visx (with d3 scales) | Bespoke visuals and full control of markup and motion | More code; build a small internal chart kit once |
| Observable Plot | Analysis memos, prototypes, statistical graphics (bands, facets) with little code | Lighter interactivity |
| Recharts | Simple standard charts in a small app | Limited for custom, dense or linked views |

Record the choice in `DESIGN.md` and wrap it in a thin internal chart kit (`components/charts/`) that applies tokens, number formats, tooltips and empty states once. Every chart goes through the kit.

Tables: TanStack Table plus TanStack Virtual above ~200 rows. Layout and controls: shadcn/ui on Tailwind.

## State and filters

- Filter state lives in the URL (search params, with `nuqs` or the router), so every view is shareable and survives reload.
- One filter model drives the whole page. Charts never hold private copies of filter state.
- Debounce text and slider inputs 150 to 300 ms. Apply select and click filters immediately.
- While new data loads, keep the old chart visible at reduced opacity with a thin progress bar. Do not flash skeletons on every filter change; skeletons are for first load.
- Cross-filter on click; show it as a removable chip; Escape clears it.
- Keyboard: every filter reachable by Tab, visible focus ring, charts offer arrow-key stepping through points or a table alternative.

## Tooltips

Show: the exact value with unit, the comparison and delta, the interval where relevant, the date or category. Appear instantly on time series (no delay), follow a vertical guide line, never cover the point being read. On touch, tap to pin.

## Motion

Motion explains change. It never decorates and never delays reading.

| Situation | Motion |
|---|---|
| Data updates after a filter | Morph marks from old to new values, 200–300 ms, ease-out. Numbers count to their new value only for headline tiles, under 400 ms. |
| First load | Fade and rise of sections, 150–250 ms, stagger at most 30–50 ms per item, total under 400 ms. Charts can draw in once. |
| Hover and press | Color or opacity only, 100–150 ms. Buttons scale to about 0.97 on press. |
| Drill-down or panel open | Expand from the clicked element (transform-origin at the trigger), 200–250 ms. |
| Frequent actions (typing in a filter, keyboard shortcuts, tooltips) | No animation. |

Use `ease-out` (or a custom curve like `cubic-bezier(0.22, 1, 0.36, 1)`) for things entering or responding; never `ease-in` for UI responses. Animate only `transform` and `opacity` on DOM elements. Respect `prefers-reduced-motion`: replace movement with instant changes or short fades. More detail: the **motion** skill.

## Performance budget

- First meaningful paint of the answer layer under 1.5 s on a typical laptop. Interactions respond under 100 ms; data refresh under 1 s or show progress.
- Aggregate in the database or the Python service; send the browser only what it draws.
- SVG up to a few thousand marks; canvas beyond that.
- Memoize chart options and data transforms; re-render only charts whose data changed.
- Move heavy client math (what-if simulation over many rows) to a Web Worker.
