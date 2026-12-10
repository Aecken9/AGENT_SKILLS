# <Project name>

Project rules for every agent (Claude reads this through CLAUDE.md, Gemini through GEMINI.md). AGENT_SKILLS core rules apply on top; this file wins where they conflict.

## Stack
- Web: Next.js (App Router), TypeScript, Tailwind, <component library>
- Data and analysis: Python <version>, <polars | pandas>, <warehouse or database>
- Charts: <library from DESIGN.md>

## Commands
| Task | Command |
|---|---|
| Dev server | `<pnpm dev>` |
| Tests | `<pnpm test>` · `<uv run pytest>` |
| Type check | `<pnpm typecheck>` |
| Lint | `<pnpm lint>` |
| Build | `<pnpm build>` |

## Layout
- `app/`: routes and pages
- `components/`: UI; `components/charts/`: the internal chart kit
- `lib/metrics/`: every metric formula, pure and unit-tested
- `lib/data/`: all data access, typed rows at a stated grain
- `analysis/`: Python analysis and experiment readouts
- `docs/`: STATUS.md, plans/, decisions/

## Project rules
- Metric math lives only in `lib/metrics/` (or the Python metrics package). Components never compute metrics.
- Every metric matches its definition in GLOSSARY.md.
- <add rules as you learn them>
