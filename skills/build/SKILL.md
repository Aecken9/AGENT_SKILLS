---
name: build
description: "Implement a spec or set of tickets by orchestrating builder subagents, one fresh agent per ticket in its own git worktree, running every unblocked ticket in parallel, merging each result, then reviewing. Small work is built inline. Use after tickets, or when the user says \"build it\", \"implement the spec\", \"work the tickets\"."
---

# Build

You orchestrate. Builders write code. Keep your own context for routing, merging and judgment.

## Small work (one ticket or under ~150 lines)

Build it yourself: name the data shape, use **tdd** for non-trivial logic, follow **lean-code**, run the checks, commit. Then **review-code**.

## Ticket work

1. **Integration branch.** Create `build/<slug>` from the current branch. All tickets merge here.
2. **Explore once.** If the tickets need facts about the code or data, start one or more `fast` explorers first. They write notes to `.agent-work/explore-<area>.md`. Every builder brief points to those notes instead of rediscovering.
3. **Ready frontier.** From `docs/plans/<slug>/tickets/README.md`, list tickets whose blockers are all done.
4. **Start builders in parallel**, one per frontier ticket, each with a fresh context:
   - In T3 Code: `delegate_task` with `isolation: "worktree"` gives the builder its own checkout from the integration branch's commit (commit before delegating; uncommitted edits stay out). Tell it the branch name to commit on.
   - Elsewhere: `git worktree add .worktrees/<NN> -b build/<slug>-<NN> build/<slug>`, with `.worktrees/` in `.gitignore`.
   - Role: `builder`, started the way the core rules say (T3 `delegate_task`, native `as-builder`, or `dispatch.sh builder --write --cwd .worktrees/<NN>`).
   - Brief: the WORKER line, the ticket path, the spec path, the explorer notes, the worktree path and branch, "commit when acceptance passes".
   - At most 4 at once unless the user says otherwise.
5. **Merge as each finishes.** Read the worker report. If `DONE`, merge its branch into `build/<slug>` (`git merge --no-ff`), run the project checks, mark the ticket done in the board. If the merge conflicts, resolve it yourself when trivial, otherwise start a fresh builder with both branches named. If `BLOCKED`, answer from the spec if you can and restart; otherwise collect the question for the user.
6. **Recompute the frontier** after every merge and start the newly unblocked tickets.
7. **When all tickets are done**, run the full checks on `build/<slug>`, then **review-code** on the whole branch. Send all P0 and P1 fixes to one fresh builder.
8. **Clean up**: `git worktree remove` each worktree, delete merged ticket branches (you created them).

## Rules

- A builder that fails the same ticket twice: stop, re-read the ticket and spec, and fix the ticket (usually it is too big or the premise is wrong) before a third try.
- Never let builders edit the plan. Plan changes are yours, and get recorded in the spec.
- Keep `docs/STATUS.md` current: tickets done, in flight, blocked.
- Merging into the main branch and pushing are **ship**'s job, and need the user's yes.
