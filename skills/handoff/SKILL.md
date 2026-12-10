---
name: handoff
description: "Save the session's state to docs/STATUS.md so another session or the other agent (Claude to Gemini or back) can continue with no loss, or resume from that file. Use when the user says \"handoff\", \"pause\", \"switch to Gemini\", \"switch to Claude\", \"pick up where we left off\", \"resume\", \"continue\", when context is nearly full, or at the end of a long session."
---

# Handoff and resume

`docs/STATUS.md` is the single source of truth between sessions and between vendors. Both agents read it at the start and write it at the end.

## Handoff (pause or switch)

1. Commit finished work. Leave unfinished work committed on its branch with a `wip:` message rather than uncommitted, unless the user objects.
2. Rewrite `docs/STATUS.md` with this shape, under 60 lines:

```markdown
# Status
Updated: <YYYY-MM-DD HH:MM> by <claude|gemini> (<model>)

## Goal
One or two sentences.

## Playbook and stage
<playbook from go>: <done stages> → **<current stage>** → <remaining stages>

## State
- Branch: <name>, last commit <sha> <message>
- Tickets: <done>/<total>; in flight: <list>; blocked: <list>
- Worktrees or background agents still running: <list or none>

## Decisions this session
- <decision>: <reason>

## Next steps (in order)
1. <specific action, with file paths>

## Open questions for the user

## Gotchas
Things the next session would otherwise rediscover (flaky test, env quirk, wrong assumption that was fixed).
```

3. Point to longer material by path (plans, notes in `.agent-work/`), never paste it.
4. Tell the user: "State saved. In the other agent, run `/handoff` (resume) or `/go`."

## Resume

1. Read `docs/STATUS.md`, then the files it points to: the current plan, spec, ticket board.
2. Check the state is real: `git status`, `git log --oneline -5`, the branch and worktrees exist, tests run.
3. Say in three lines: where things stand, what you will do next, anything that does not match the file.
4. Continue the recorded playbook from the current stage with **go**.
