---
name: design-review
description: "Critique and audit a dashboard or UI in a real browser. Two isolated reviewers run in parallel, one scoring the design (decision clarity, hierarchy, chart fit, interaction, polish) and one auditing technical quality (accessibility, responsiveness, performance, states, slop patterns), then findings are ranked P0 to P3 and fixed. Use after building UI, before shipping, or when the user says \"critique\", \"audit the design\", \"does this look good\", \"review the UI\"."
---

# Design review

Look at the real rendered page, not the code. Two independent reviewers find more than one.

## 1. Capture

Start the app. With `playwright-cli`, open each view and capture at 1440, 1024 and 390 wide: the default state, one filtered state, one drill-down, the empty state, and loading if you can force it. Save to `.agent-work/screens/<view>-<state>-<width>.png`. Also record console errors.

Optional deterministic check for web UI: `npx impeccable detect <src-dir>` flags common slop patterns with no model involved. Include its output for reviewer B if it runs.

## 2. Two isolated reviewers in parallel

Each gets the screenshots, `PRODUCT.md`, `DESIGN.md`, the view's shape notes, and the path to `<AGENT_SKILLS>/skills/dashboard-design/SKILL.md`. They never see each other's output. Use the `reviewer` role for one and `designer` for the other, so different models look when your roles allow.

**A. Critique** (scores 1 to 5, with evidence, per criterion):
1. Five-second answer: is the decision-relevant answer obvious at the top?
2. Hierarchy and read order: answer → drivers → detail.
3. Chart fit: does each chart match its comparison (see the charts reference)?
4. Honesty: comparisons named, uncertainty visible, axes sane, no false precision.
5. Interaction: filters, drill-downs, tooltips and what-if controls help the decision.
6. Craft: alignment, spacing rhythm, type scale, color discipline, number formats.
7. Distinctiveness: does it look made for this product, or like a template?

**B. Audit** (findings with severity):
- Accessibility: contrast, focus visible, keyboard reachability, labels, chart text alternatives, reduced motion.
- Responsive: overflow, clipped labels, unreadable charts at 1024 and 390.
- States: loading, empty, error, partial, stale, long labels, extreme numbers.
- Performance: layout shift, slow interactions, too many marks in SVG.
- Slop: anything from the dashboard-design slop list.

## 3. Synthesize and fix

Merge into one list ranked P0 (wrong numbers, broken flow, unreadable) → P3 (polish). Present as a table:

| Severity | Where | Before | After | Why |
|---|---|---|---|---|

Fix P0 and P1 directly (or brief a `designer` subagent), re-capture, and confirm. Ask the user only about taste calls, with a recommendation and before/after screenshots. Report the scores, what was fixed, and what remains.
