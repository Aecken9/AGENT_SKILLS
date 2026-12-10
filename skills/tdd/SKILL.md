---
name: tdd
description: "Test-driven development in a red-green-refactor loop, one vertical slice at a time, with guidance on good tests (behavior through public interfaces, real data shapes, no over-mocking). Use when building non-trivial logic, metrics, statistics, parsers, pricing or money math, fixing a bug that needs a regression test, or when the user says \"tdd\", \"test first\", \"write tests\"."
---

# TDD

The test is the agent's eyes. A failing test first proves the test can fail; passing it proves the code works.

## Loop

1. **Pick one behavior**, the thinnest slice the ticket needs.
2. **Red.** Write one test for it through the public interface. Run it. Confirm it fails for the right reason (an assertion, not an import error).
3. **Green.** Write the least code that passes. Run the test.
4. **Refactor.** Clean up names and duplication with the test green. Run the full related suite.
5. Commit. Next behavior.

## Good tests

- **Test behavior, not implementation.** Assert on outputs and visible effects, through the interface callers use. A refactor that keeps behavior should not break tests.
- **Real shapes.** Use realistic fixtures: actual column names, a few rows of real-looking data, edge values (zero, negative, null, empty, one row, duplicates, month and year boundaries, timezone edges).
- **Mock only at boundaries you do not own**: network, time, randomness, third-party APIs. Never mock your own modules to make a test pass.
- **One reason to fail per test.** Name it after the behavior: `computes_incremental_margin_net_of_promo_cost`.
- **Numbers**: assert money and statistics with explicit tolerances, and check one case by hand in a comment.
- **Fast first**: unit tests for logic, a few integration tests for data access, browser tests only for critical flows.

## Where to put the seam

Test at the deepest module that owns the behavior. For a dashboard: the metric calculation and data transforms get unit tests; the API route gets an integration test; one browser test covers load, filter and drill-down.

## Stack defaults

TypeScript: the project's runner (Vitest if none). Python: pytest. Browser: Playwright Test. Use what the project already has.
