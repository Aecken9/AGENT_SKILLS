---
name: plan-review
description: "Review a brief or spec before building, through parallel isolated lenses (product, design, engineering, data and statistics) plus a read from the other vendor's model, then fix the plan and ask the user only the taste calls. Use after spec for large work, or when the user says \"review the plan\", \"poke holes in this\", \"autoplan\"."
---

# Plan review

Bugs are cheapest in the plan. Several independent readers find more than one careful reader.

## 1. Pick lenses

Always **engineering**. Add the others that apply:

| Lens | Asks |
|---|---|
| Product | Is this the smallest version that proves value? What is missing for the user's real decision? What could be cut? |
| Design | Does each view serve one decision? Is the hierarchy clear in five seconds? Are empty, loading and error states covered? |
| Engineering | Are the data shapes right? Are modules deep with small interfaces? What breaks at 10x data? What is untestable? |
| Data and statistics | Are metrics defined exactly? Is the counterfactual sound? Is there a sample size, bias or leakage problem? |

## 2. Run them in parallel

For each lens, write a brief to `.agent-work/briefs/plan-review-<lens>.md`: the paths to the brief and spec, the lens questions, and "write findings to `.agent-work/plan-review-<lens>.md`". Start one `reviewer` role per lens, all at once, each with a fresh context. They must not see each other's findings.

At the same time, run **second-opinion** on the spec as a whole, so one read comes from the other vendor.

## 3. Synthesize

Read all findings. Merge duplicates. Drop anything not supported by the plan's text. Sort into:

- **Fix now**: clear defects with one right answer. Edit the spec directly.
- **Taste calls**: real choices between good options. Ask the user, all at once, each with your recommendation.
- **Noted risks**: real but not worth acting on now. Add them to the spec's risks section.

## 4. Close

Set the spec's status to `reviewed`, record any decisions in `docs/decisions/`, update `docs/STATUS.md`. Report: count per category, the taste questions, and the next step (**tickets**).
