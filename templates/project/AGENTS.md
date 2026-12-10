# <Project name>

Project rules for every agent (Claude reads this through CLAUDE.md, Gemini through GEMINI.md, Antigravity directly).

Core rules: if `<AGENT_SKILLS>/core/AGENTS.md` is not already in your context, read it now and follow it. Skills live in `<AGENT_SKILLS>/skills/`. This file wins where the two conflict.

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
