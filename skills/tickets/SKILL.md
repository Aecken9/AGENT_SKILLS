---
name: tickets
description: "Break a spec, plan or conversation into thin vertical-slice tickets (each one working end to end, data to UI) with explicit blocking edges, as local markdown files. Use after spec or plan-review, or when the user says \"break this down\", \"make tickets\", \"what are the steps\"."
---

# Tickets

Each ticket is a tracer bullet: a thin slice that works end to end and can be checked on its own. Not "build the database layer", but "one metric, from table to chart, for one filter".

## Write them

Folder: `docs/plans/<slug>/tickets/`. One file per ticket, `NN-<short-title>.md`, numbered in a sensible build order:

```markdown
# NN <Title>
Blocked by: none | 01, 03
Size: S (under 2h) | M (half day) | L (split it)
Status: todo | in-progress | done

## Goal
One or two sentences: what works after this ticket that did not before.

## Acceptance
- [ ] Checkable statements. Include the test that proves each one.

## Touches
Files or modules expected to change. Spec section: ../spec.md#<section>

## Notes
Data shapes, edge cases, anything the builder should not have to rediscover.
```

Also write `docs/plans/<slug>/tickets/README.md` with a table: number, title, blocked by, size, status. This is the board.

## Rules

- **Vertical, not horizontal.** Every ticket ends in something a test or a person can see working.
- **First ticket is the skeleton**: the thinnest path through every layer, with fake or fixture data if needed.
- **No L tickets.** Split them.
- **Blocking edges are real dependencies only**, so as many tickets as possible can run in parallel. Two tickets that edit the same file heavily should block one on the other to avoid merge conflicts.
- Each ticket must make sense to a builder who reads only the ticket, the spec section it links, and the code.

## Next

Update `docs/STATUS.md` with the ticket count and the ready frontier (tickets with no open blockers). Next step: **build**.
