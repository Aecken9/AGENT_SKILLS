---
name: ship
description: "Final gate before work leaves the machine. Runs every check, confirms review and QA happened, writes the pull request description and changelog line, updates project status, then asks the user before pushing, opening a PR, merging, or deploying. Use when the user says \"ship it\", \"open a PR\", \"we're done\", \"deploy\", or at the end of the go pipeline."
---

# Ship

Nothing leaves the machine without evidence and the user's yes.

## 1. Gate checklist

Run each and record the result. Stop at the first failure and fix it (or report it).

- [ ] Working tree clean, all work committed on the feature or build branch.
- [ ] Branch is current with the main branch (`git fetch` then merge or rebase only with the user's yes if history would be rewritten).
- [ ] Install, type check, lint, and the full test suite pass.
- [ ] Build passes (`next build` or the project's equivalent).
- [ ] **review-code** ran on this diff, and no P0 or P1 findings are open.
- [ ] **qa** ran for any UI change, and no P0 defects are open.
- [ ] For analysis or metric changes, **second-opinion** ran on the method.
- [ ] No secrets, `.env` files, large data files or `.agent-work/` in the diff.
- [ ] Migrations, if any, are reversible and listed.

## 2. Write the PR description

Save to `.agent-work/pr-body.md`. At most 40 lines:

```markdown
## Why
The goal, in the user's terms.

## What changed
The smallest picture that makes the change clear: a short list, a before/after, or a diagram.

## Evidence
Checks run and their results. Screenshots for UI.

## Risk
One-way door or two-way door. What could break, for whom, and how to roll back.
```

Title: `type(scope): subject` (feat, fix, refactor, perf, docs, chore).

## 3. Ask

Tell the user what is ready and ask for each outward action separately, with your recommendation:
- push the branch,
- open the pull request,
- merge,
- deploy (name the target and environment).

Run only what they approve.

## 4. Close

Update `docs/STATUS.md` (shipped, what is next), mark tickets done, and suggest **improve-skills** if anything in the session went badly.
