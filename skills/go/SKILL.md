---
name: go
description: "Main entry point for any substantial task. Reads project status, picks a playbook (new product, feature, dashboard, data analysis, bug, refactor, investigation, resume), then runs the right skills and subagents in order with approval gates. Use when the user types /go, says \"take this\", \"run the pipeline\", \"build this\", \"work on X\", or starts multi-step work without naming a skill."
---

# Go

One command that turns a request into finished, checked work. You are the orchestrator: you plan, route, start subagents, and synthesize. Workers do the hands-on work.

## 1. Orient (always)

1. Read `docs/STATUS.md` if it exists. If a stage is in progress, say so and continue it unless the user's request says otherwise.
2. If the project has no `PRODUCT.md`, `docs/STATUS.md` or `GLOSSARY.md` and the work is more than a quick fix, offer **setup-project** first.
3. Restate the goal in one sentence and name the smallest result that meets it.
4. Size it:
   - **Tiny** (under ~30 lines, one file, obvious): do it directly with **lean-code**, run checks, commit. Skip the playbooks.
   - **Small** (one session, clear scope): the playbook without the frame and plan-review gates.
   - **Large** (unclear scope, new product area, several sessions): the full playbook.
5. Pick the playbook below. Copy its steps into your todo list word for word, then work through them.

## 2. Playbooks

Each step names the skill that does it. Load that skill and follow it.

**New product or major feature**
1. **frame**: challenge the idea, settle decisions, write the brief. Gate: user approves the brief.
2. **spec**: data shapes, modules, interfaces, test plan. Use **diagram** for anything with more than three moving parts.
3. **plan-review**: parallel lens reviews plus a cross-vendor read. Gate: user answers only the taste questions.
4. **tickets**: vertical slices with blocking edges.
5. **build**: implementers per ticket across the ready frontier.
6. **review-code**, then **qa** for anything with a UI.
7. **ship**: final gate. Ask before pushing.

**Feature in an existing product**
1. If the scope is unclear, a short **frame**. Otherwise skip.
2. **spec** (skip for small), then **tickets** if more than two slices.
3. **build** → **review-code** → **qa** if UI → **ship**.

**Dashboard or data view** (the most common job here)
1. **frame** in its dashboard mode: the decisions the view supports, who reads it, how often.
2. **dashboard-design**: shape the view in words, pick charts, define interactions.
3. For a new view or a contested layout: **arena** with two or three layout directions. Otherwise skip.
4. **build** with realistic data, never lorem ipsum.
5. **design-review** in a real browser, then **motion** for transitions if the view changes on filter.
6. **review-code** → **qa** → **ship**.

**Data analysis or experiment readout**
1. **experiment-analysis**: decision, metric, method, data checks, estimate, memo.
2. **second-opinion** on the method and the conclusion before anyone acts on the numbers.
3. If the result needs a view, continue with the dashboard playbook.

**Bug**
1. **debug**: reproduce, minimize, find the root cause, fix, regression test.
2. **review-code** in light mode (one reviewer) for anything touching money, data writes, or auth.

**Refactor**
1. **codebase-design** to find the target shape. **codebase-map** first on a large repo.
2. **tickets** if it spans more than one session, then **build** with behavior-preserving tests first.
3. **review-code**.

**Investigation or question** (read-only)
1. Start explorer subagents in parallel, one per sub-question. Use **codebase-map** on large repos.
2. Answer with file references. Offer **diagram** if a picture would help.

**Resume, or switch between Claude and Gemini**
1. **handoff** in resume mode, then continue the playbook recorded in `docs/STATUS.md`.

## 3. Rules while running

- **Gates.** Stop for the user only at the gates above, for the actions the core rules list as ask-first, and for real taste or product calls. Everything else: decide, note it, continue.
- **Delegation.** Hands-on work goes to subagents with fresh context: explorers for facts, builders for tickets, reviewers for checks. Keep planning, routing and synthesis in this session. Start independent subagents in parallel. Pass file paths, not pasted content.
- **Roles.** Ask for roles, never models. `config/models.conf` decides who runs each role. Same vendor as you: native agent (`as-explorer`, `as-builder`, `as-reviewer`, `as-designer`, `as-analyst`, `as-judge`). Other vendor: `<AGENT_SKILLS>/scripts/dispatch.sh <role> --brief <file>`.
- **Briefs.** Write each brief to `.agent-work/briefs/<task>.md`: first line `Read <AGENT_SKILLS>/core/WORKER.md first.`, then the goal, the task, the files to read, the acceptance bar, where to write notes.
- **Efficiency.** Always on: **lean-code** for code, **unslop** for prose the user will read.
- **Status.** After each stage, update `docs/STATUS.md`: stage, decisions, files produced, next step. Keep it under 60 lines and rewrite it, don't append forever.
- **Done.** Finish with: what was built, evidence (checks and results), what you skipped, and the next step.
