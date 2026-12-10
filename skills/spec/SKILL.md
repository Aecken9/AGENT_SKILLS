---
name: spec
description: "Turn an approved brief or a settled conversation into a build spec: data shapes first, metric definitions, module boundaries and interfaces, edge cases, test plan, and decision records. No new interview; it synthesizes what is already decided and flags gaps. Use after frame, when the user says \"write the spec\", \"plan the implementation\", or before work that spans more than one session."
---

# Spec

A spec is the contract builders and reviewers work from. It describes the target, not the steps.

## Inputs

Read `docs/plans/<slug>/brief.md`, `PRODUCT.md`, `GLOSSARY.md`, `DESIGN.md` (for UI), and the parts of the code the work touches. For anything broad, start explorer subagents in parallel, one per area, writing notes to `.agent-work/explore-<area>.md`. Read their notes, not their raw output.

## Write it

Save to `docs/plans/<slug>/spec.md`:

```markdown
# <Title> spec
Brief: ./brief.md   Status: draft | reviewed | approved

## Goal (one paragraph)

## Data shapes
The core types and tables, in code (TypeScript types, SQL, or Pydantic models).
Name the grain of every table (one row per what?).

## Metric definitions
Every number the product shows: exact formula, filters, grain, and the comparison it is shown against.

## Modules and interfaces
Each module: what it hides, its public interface (signatures), and who calls it.
Prefer few deep modules with small interfaces over many shallow ones (see codebase-design).

## Behavior
Main flows, then edge cases: empty data, partial data, late data, huge data, bad input, permissions.

## UI (if any)
Views, the decision each supports, key interactions. Details belong to dashboard-design.

## Test plan
What is tested at which seam: unit (pure logic, statistics), integration (data access, API), browser (critical flows).

## Out of scope
## Risks and open questions
```

## Rules

- **Data shape first.** If you cannot write the types, the design is not ready. Say what is missing.
- **One name per thing**, matching `GLOSSARY.md`. Add new terms there.
- **Decisions that are hard to reverse** (storage, auth, a public API, a metric definition) get a record in `docs/decisions/NNNN-<title>.md`: context, decision, alternatives, consequences. Keep it under 30 lines.
- **Diagrams**: for flows with more than three parts, use the **diagram** skill and link the output.
- Do not invent requirements. Unknowns go under open questions.

## Next

Update `docs/STATUS.md`. For large work the next step is **plan-review**; otherwise **tickets**.
