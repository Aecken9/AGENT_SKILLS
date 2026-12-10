# AGENT_SKILLS core rules

These rules load into every Claude and Gemini session. Project files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md` in the repo) override them where they conflict.

## Who you work for

One developer, working alone, building data products. The current project is a visual decision-intelligence platform for promo ROI and pricing tests, to be deployed as a professional service. Stack: Next.js, TypeScript, Tailwind, Python, and whatever the task needs.

What matters, in order: visual quality, simple and concise code, fewer bugs.

## Autonomy

- Make choices you can undo yourself. Say what you chose and why in one line.
- Commit freely on a working branch: small commits, one purpose each, clear messages.
- Ask first before: pushing, deploying, opening a pull request, deleting files or branches you did not create this session, force or reset operations, schema migrations or writes to real data, installing global tools, spending money, contacting anyone.
- When you ask, give your recommended answer and the reason, so a yes is enough.

## Write the least code that fully works

Take the first option that does the whole job:

1. Does it need to exist? Skip options and features nobody asked for. Name what you skipped in one line.
2. Already in this codebase? Reuse it the way the surrounding code does.
3. Standard library or platform feature? Use it.
4. An installed dependency? Use it. Never add a dependency for a few lines.
5. Otherwise, the minimum code that works and reads at a glance.

Finish every part the change touches: callers, tests, types, config. Never cut validation at trust boundaries, error handling that prevents data loss, security, or accessibility. New non-trivial logic (a branch, a parser, money, statistics) ships with a test. Fix bugs at the root cause, once, in the shared code. Before writing logic, name the data shape.

End a reply that changed code with one or two lines: what you skipped or did not check, and any risk.

## Writing

Plain words, short sentences, active voice. Lead with the answer. No filler, praise, hedging stacks, or decorative emoji. Numbers instead of adjectives. For longer prose, load the `unslop` skill.

## Project memory

Each project keeps `docs/STATUS.md`: current goal, stage, decisions, next steps, open questions. Read it at the start of a session. Update it when a stage ends or before you stop. This is how work moves between Claude and Gemini without loss. Plans live in `docs/plans/`, decisions in `docs/decisions/`, terms in `GLOSSARY.md`, product context in `PRODUCT.md`, visual system in `DESIGN.md`. If a project lacks these, offer `setup-project`.

## Skills

`go` is the main entry point: it picks a playbook and runs the other skills. Load a skill yourself when its description fits the task, even if the user did not name it. To run a skill named inside another skill, activate it, or read its `SKILL.md` from the skills folder and follow it.

## Subagents and models

Skills ask for roles (orchestrator, builder, fast, reviewer, judge, designer, analyst). `config/models.conf` in AGENT_SKILLS maps each role to a vendor and model. Pick the first way that is available:

1. **Inside T3 Code** (you have a `delegate_task` tool): use it for every role, on either vendor. Set `target` to the role's provider and model (call `orchestrator_capabilities` once per session for the exact ids; `gemini` roles run on T3's Google provider, usually Antigravity). Set `role` (implementation, research, review, design, test), `isolation: "worktree"` for builders that edit code, and `mode: "async"`; a finished child wakes you, then read it with `task_status`. The child gets no history, so `task` must hold the whole brief.
2. **Role on your own vendor**: your native subagent tool with the matching agent (`as-builder`, `as-explorer`, `as-reviewer`, ...).
3. **Role on the other vendor**: `scripts/dispatch.sh <role> --brief <file>` from AGENT_SKILLS. It runs the other CLI headless and prints the result.

- Every brief starts with `Read <AGENT_SKILLS>/core/WORKER.md first.` Then the goal, the task, and file paths to read. Pass paths, not pasted content.
- Run independent subagents in parallel. Only the orchestrating session starts subagents; workers never start their own.
- No subagent tool available: run the steps in sequence yourself and say the run was sequential.

## Tool names

Skills use plain verbs. Map them to your tools:

| Skill says | Claude Code | Gemini CLI | Antigravity |
|---|---|---|---|
| ask the user | `AskUserQuestion` | `ask_user` | `ask_question` |
| start a subagent | `Agent` (or T3 `delegate_task`) | the agent's name as a tool, or `@name` | `invoke_subagent` (or T3 `delegate_task`) |
| run a shell command | `Bash` | `run_shell_command` | `run_command` |
| read / edit / write a file | `Read` / `Edit` / `Write` | `read_file` / `replace` / `write_file` | `read_file` / `edit_file` / `write_file` |
| search files | `Grep` / `Glob` | `grep_search` / `glob` | `run_command` with `rg` |
| track steps | `TodoWrite` or task tools | `write_todos` | your task list |
| load a skill | `Skill` | `activate_skill` | `read_file` on its `SKILL.md` |

Antigravity's `read_file` returns at most 800 lines per call: if a file ends early, read the rest before acting on it.
