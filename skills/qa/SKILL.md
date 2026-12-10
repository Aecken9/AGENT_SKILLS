---
name: qa
description: "Test a running web app in a real browser with playwright-cli: walk the critical flows, check console and network errors, screenshot at several widths, fix what breaks, and add a regression test for each fix. Use after building anything with a UI, when the user says \"test it\", \"QA this\", \"check it works in the browser\", or gives a localhost or staging URL."
---

# QA

Types and unit tests do not prove the page works. Look at it.

## Setup

- Needs `playwright-cli` (`npm i -g @playwright/cli@latest`). If missing, tell the user the install command and why, then fall back to the project's own Playwright tests if any.
- Start the dev server if it is not running (check the project's `package.json` scripts). Use a named session so parallel agents do not collide: `playwright-cli -s=qa-<slug> open <url>`.
- Commands you will use (`-s=<session>` before each): `open <url>`, `goto <url>`, `snapshot` (element refs), `click <ref>`, `fill <ref> <text>`, `press <key>`, `resize <w> <h>`, `screenshot --filename=<path>`, `console`, `requests`, `route <pattern>` (mock slow or failing API calls to force loading and error states), `close`. Run `playwright-cli --help` if unsure.

## Pass

1. **List the flows** from the spec or ticket acceptance criteria. For a dashboard: first load, each filter, each drill-down, empty data, slow data, an error from the API. Force the last three with `route` on the data endpoint.
2. **Walk each flow.** After each step take a snapshot, and check the console and network for errors (failed requests, 4xx/5xx, React warnings, hydration errors).
3. **Screenshot** the key states at 1440, 1024 and 390 wide (`resize`, then `screenshot --filename=.agent-work/screens/<flow>-<width>.png`). Look at them: overlapping text, clipped labels, horizontal scroll, layout shift, unreadable charts on mobile.
4. **Numbers.** For data views, spot-check two or three displayed numbers against the source (a query or the API response). A wrong number is a P0.
5. **Keyboard and accessibility basics**: tab through the main controls, visible focus, labels on inputs, chart has a text alternative or a table view.

## Fix loop

For each defect: reproduce it, fix the root cause, add a regression test at the cheapest level that catches it (unit over browser where possible), re-run the flow. Commit each fix on its own.

## Report

A table: flow, result (pass, fixed, open), evidence (screenshot path or test name). List open defects with severity (P0 to P3). Close the browser session (`playwright-cli -s=qa-<slug> close`).
