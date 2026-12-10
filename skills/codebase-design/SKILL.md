---
name: codebase-design
description: "Design and improve code structure around deep modules (a lot of behavior behind a small interface, at a clean seam, testable through that interface). Surveys a codebase for shallow modules, needless layers and tangled dependencies and proposes the few changes worth making. Use when designing modules, planning a refactor, when code is hard to change or trace, or when the user says \"architecture\", \"clean this up\", \"this is a mess\", \"refactor\"."
---

# Codebase design

Agents speed up coding and speed up entropy. Spend a little on design every day.

## Principles

- **Deep modules.** A module earns its keep by hiding complexity behind a small interface. Many tiny pass-through modules make code harder to trace, not easier.
- **Data shape first.** Get the core types and the grain of each table right; most code follows from them.
- **One owner per piece of state.** Shared mutable state between modules is where bugs breed.
- **Seams where things vary.** Put interfaces where you will actually swap implementations (a data source, a model provider), not everywhere.
- **Minimize reader load.** Count the layers a reader must open to follow one request. Collapse one-caller wrappers. Shrink mutable scope.
- **Subtract before you add.** Remove dead code and unused options before building on top.

## For a data product (default shape)

- `lib/metrics/` (or a Python package): pure functions for every metric and statistic. No I/O. Fully unit-tested. The single source of truth for numbers.
- `lib/data/` or `server/queries`: all database and warehouse access, returning typed rows at a stated grain.
- API routes or server actions: thin. Validate input, call data, call metrics, return.
- UI: components get ready-to-render data. No metric math in components.

## Survey mode

When asked to improve an existing codebase:

1. Map it. On large repos use **codebase-map**; otherwise start explorer subagents per top-level area.
2. List candidates: shallow modules, duplicated logic (especially metric math in several places), layers with one caller, circular imports, giant files, state shared across modules.
3. For each candidate: the problem, the proposed shape, the files touched, the risk, and a size. Rank by value over cost.
4. Present the top three to five. Offer **diagram** for before/after. Grill the chosen one through **frame** before changing code.
5. Refactors are behavior-preserving: tests first, then move.
