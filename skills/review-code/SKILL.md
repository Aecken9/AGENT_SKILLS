---
name: review-code
description: "Review a diff (uncommitted work, a branch, or since a commit) with parallel isolated reviewers for correctness, simplicity and standards, and spec match, plus a cross-vendor read for risky changes. Verifies every finding, fixes the clear ones, and asks about judgment calls. Use after building, before shipping, or when the user says \"review this\", \"check my changes\", \"find bugs\"."
---

# Review code

Independent reviewers that never see each other's findings catch more than one reviewer reading twice.

## 1. Fix the target

Find the base: the merge base with the main branch, or what the user named. Confirm it resolves (`git rev-parse <base>`) and the diff is not empty (`git diff <base> --stat`). Fail here, not inside subagents. Find the spec: `docs/plans/*/spec.md` for this work, or the ticket. Find the standards: `AGENTS.md`, lint config, `DESIGN.md` for UI.

## 2. Choose the depth

- **Light** (bug fix, under ~100 lines, no money or data writes): one `reviewer` on correctness.
- **Standard**: three reviewers in parallel.
- **Deep** (money, pricing math, statistics, auth, data deletion, migrations, or over ~800 lines): the three, plus **second-opinion** on the diff.

## 3. The three lenses

Write one brief per lens to `.agent-work/briefs/review-<lens>.md` with the base, the diff command, the relevant paths, and where to write findings. Start all at once, each with a fresh context, role `reviewer`.

1. **Correctness**: logic errors, off-by-one, null and empty cases, async races, wrong units or currency, timezone and date bugs, floating point in money, SQL that fans out on joins, error paths that lose data, security at trust boundaries.
2. **Simplicity and standards**: code that could be deleted or reuse something existing, needless abstraction or config, one-caller wrappers, dependencies added for a few lines, naming that disagrees with `GLOSSARY.md`, broken project conventions, missing tests for non-trivial logic.
3. **Spec match**: does it do what the spec and ticket asked, all of it, and nothing extra? Skip if there is no spec, and say so.

## 4. Verify, then act

For each finding: open the code, check it is real (read callers, run the test or a quick script). Drop what you cannot confirm. Then:

- **Auto-fix**: clear defects with one right fix. Fix them, add a test where the bug was logic, commit.
- **Ask**: fixes that change behavior or involve a trade-off. Batch these for the user with your recommendation.
- **Note**: P3 polish, listed but not fixed unless trivial.

## 5. Report

```
Reviewed <base>..HEAD (<n> files, <lines> lines), depth: <light|standard|deep>
Fixed: <n> (one line each)
Needs your call: <n> (each with a recommendation)
Noted: <n>
Checks after fixes: <commands and results>
```
