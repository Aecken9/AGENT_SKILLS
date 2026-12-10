---
name: debug
description: "Disciplined loop for hard bugs, wrong numbers and performance regressions. Build a check that goes red on the bug, shrink it, test one hypothesis at a time with instrumentation, fix the root cause, keep the check as a regression test. Use when something is broken, a number is wrong, a test is flaky, something got slow, or the user says \"debug\", \"why is this\", \"it's broken\"."
---

# Debug

Guessing is slow. A red check you can run in seconds is fast.

## 1. Reproduce

Build the fastest feedback loop that goes red on this bug: a failing test, a script, a query, a browser step. Write down the exact command. If you cannot reproduce it, gather more evidence (logs, the data row, the input) before changing code.

## 2. Minimize

Shrink the input and the code path until removing anything makes the bug vanish. For data bugs: find the smallest set of rows that gives the wrong number.

## 3. Hypothesize and test

List 2 or 3 candidate causes. For each, predict what you would see if it were true, then check with one instrument: a log line, an assert, a print of the intermediate value, a query. One hypothesis at a time. Record what each check showed.

If two fixes based on the same assumption both fail, stop. Write the assumption down and test it directly before another fix.

## 4. Fix the root cause

Fix it once, where it originates, not where it shows. Grep every caller of what you change. For data: fix the transform, not the chart.

## 5. Lock it

Turn the red check into a regression test in the suite. Run the related tests. Remove temporary instrumentation.

## Common causes in this stack

- **Wrong numbers**: join fan-out (duplicated rows), wrong grain, timezone shifts at day boundaries, mixed currencies or units, integer division, floating point in money, nulls dropped by filters, stale cache.
- **React and Next.js**: server and client rendering different output (hydration), stale closures, effects firing twice in dev, missing keys, caching of fetch or route data.
- **Slow**: N+1 queries, pulling rows into JS or Python to aggregate, re-rendering every chart on each filter, unvirtualized tables, missing indexes.

## Report

Root cause in one sentence, the fix, the regression test name, and how you proved it.
