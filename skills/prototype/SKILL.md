---
name: prototype
description: "Build a quick throwaway prototype to settle a design or behavior question cheaply, either a single self-contained HTML file or several toggleable UI variants on one route, then record what it decided and delete it. Use when a decision could be settled by trying it, for chart or layout choices, interaction ideas, or when the user says \"prototype\", \"mock up\", \"sketch\", \"let me see it\"."
---

# Prototype

When a question can be settled by building a rough version in minutes, build it instead of debating it.

## Pick the form

- **Single HTML file** for logic, a chart type, or an interaction: one file in `.agent-work/prototypes/<topic>.html`, inline data, a CDN chart library if needed (Observable Plot, ECharts or Vega-Lite). Open it with `playwright-cli open file://...` and screenshot it.
- **Variants on one route** for UI inside the real app: a temporary route (for example `app/_proto/<topic>/page.tsx`) with a switcher across 2 to 4 variants that differ radically, not in small details. Use realistic data, real components and real tokens.

## Rules

- State the question first, in one line: "Does a waterfall or a bar-with-baseline make incremental margin clearer?"
- Throwaway quality: no tests, no error handling, no abstraction. But real-looking data, or the answer will be wrong.
- Time-box it. If it grows past the question, stop.
- Show the user screenshots and say what each variant tests.

## Close

Write the answer in one or two lines in the spec or `docs/decisions/`, then delete the prototype files and route. Never let prototype code reach the main branch.
