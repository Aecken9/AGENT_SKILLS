# Design system

Values marked (default) are starting points until the project sets its own.

## Color tokens (default)
| Token | Light | Dark | Use |
|---|---|---|---|
| bg | #FAFAF9 | #0C0C0E | page |
| surface | #FFFFFF | #151518 | cards, panels |
| border | #E7E5E4 | #26262B | dividers, only where needed |
| text | #1C1917 | #F4F4F5 | primary text |
| text-muted | #78716C | #A1A1AA | secondary text, axis labels |
| accent | #2563EB | #60A5FA | primary action, focus series |
| positive | #15803D | #4ADE80 | good change |
| negative | #B91C1C | #F87171 | bad change |
| warning | #B45309 | #FBBF24 | caution, stale data |

Data palette, categorical (Okabe-Ito base): #0072B2, #E69F00, #009E73, #CC79A7, #56B4E9, #D55E00, #F0E442, #000000.
Context gray for de-emphasized series: #A8A29E (light), #52525B (dark).

## Type (default)
- Family: <choose deliberately; must have tabular figures>
- Scale (px): 12 / 14 / 16 / 20 / 32
- Weights: 400, 500, 600
- Numbers: `tabular-nums` everywhere they align

## Space and shape
- Spacing scale: 4, 8, 12, 16, 24, 32, 48
- Grid: 12 columns, 24 px gutters at desktop
- Radius: 6 px for controls, 8 px for cards. No shadows on cards; use surface contrast.

## Components
- UI: <shadcn/ui on Tailwind>
- Charts: <ECharts | visx | Observable Plot>, wrapped in `components/charts/`
- Tables: TanStack Table (+ Virtual above ~200 rows)

## Motion
- Ease: `cubic-bezier(0.22, 1, 0.36, 1)`; durations 150 / 200 / 300 ms
- Respect `prefers-reduced-motion`
