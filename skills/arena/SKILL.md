---
name: arena
description: "Run several candidates at the same task in parallel (different models or different design directions), have a judge from another vendor score them against a rubric, pick the best base, and graft the strongest parts of the others into it. Use for new dashboard layouts, contested designs, tricky algorithms, or when the user says \"arena\", \"try a few versions\", \"bake-off\", \"show me options\"."
---

# Arena

One attempt locks in its first shape. Several attempts plus a blind judge find a better one.

## 1. Frame (every candidate gets the same brief)

- The artifact: what each candidate produces, and where (`.agent-work/arena/<topic>/<label>/`, or a separate route such as `/arena/a`, or a worktree per candidate for code).
- The rubric: 3 to 6 concrete, gradable criteria for this task. For a dashboard: five-second answer clarity, chart fit to data, visual hierarchy, interaction usefulness, code size and reuse, accessibility. Candidates do not see the rubric.
- For design work, give each candidate a different **direction** in one line (for example: "dense analyst console", "executive story with one hero chart", "comparison-first small multiples").

## 2. Fan out

Start 2 to 4 candidates in parallel with fresh contexts. Spread them across roles so both vendors take part: for example `designer` and `builder` natively, plus one through `dispatch.sh <role> --write` on the other vendor. Label them A, B, C, D. Record which model made which, in `.agent-work/arena/<topic>/labels.md`, and keep that out of the judge's brief.

## 3. Judge

Screenshot UI candidates at 1440 and 390 with `playwright-cli` so the judge sees them. Start the `judge` role (from the other vendor when possible) with: the task, the rubric, the candidate paths and screenshots, labels only. It writes `.agent-work/arena/<topic>/scorecard.md`.

## 4. Pick and graft

Read the scorecard and look at the candidates yourself. Choose a base. Graft only specific, named parts from the others (a chart choice, a filter pattern, a helper function), not whole sections. Build the merged result on the base, or brief one builder to do it.

## 5. Report

Show the user the scorecard summary, the base chosen and why, what was grafted from where, and the screenshot paths. Delete losing candidate routes, worktrees and branches you created.
