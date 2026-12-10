# Source repository survey

Explored 2026-12-10. Each entry covers what the repo is, what stands out, what to take, and what to leave.

## Overview

| Repo | Category | Form | Weight | License | Gemini support |
|---|---|---|---|---|---|
| gstack (garrytan) | Engineering process | ~80 slash-command skills + Bun tooling, browser daemon, hooks | Heavy | MIT | Yes (hosts system) |
| pstack (cursor/plugins) | Engineering rigor | 1 router skill (`poteto-mode`), 22 playbooks, ~20 principle skills | Medium | MIT | Partial (Cursor-first, Claude adapter) |
| mattpocock/skills | Engineering process | ~40 small, composable SKILL.md files | Light | MIT | Yes (`gemini skills install`) |
| emilkowalski/skills | Design: motion and polish | 22 focused skills + 2 cheatsheets | Light | MIT | Generic SKILL.md |
| impeccable (pbakaus) | Design: UI quality | 1 skill, 24 commands, 62-rule detector CLI, live mode, hooks | Heavy | Apache-2.0 | Yes |
| taste-skill (Leonxlnx) | Design: marketing sites | 1 large skill, references, asset library, browser gate | Heavy | MIT | Generic SKILL.md |
| Playwright CLI (microsoft) | Verification | CLI + installable skills | Tool | Apache-2.0 | Any agent with a shell |
| graphify | Efficiency: codebase context | Python CLI + skill + hooks, builds a knowledge graph | Medium | Apache-2.0 | Yes (extension + hook) |
| ponytail | Efficiency: less code | 6 skills + hooks, always-on mode | Light | MIT | Yes (extension) |
| coolify | Deployment | Self-hosted PaaS with REST API, CLI and MCP server | Platform, not skills | Apache-2.0 | Via MCP/CLI |
| archify | Visualization | 1 skill + Node renderer, 10 diagram types to interactive HTML | Medium | Apache-2.0 | Generic SKILL.md |

All licenses allow copying and adapting with attribution.

## Engineering

### gstack
Garry Tan's "virtual team" of slash-command roles.

Strengths:
- The full loop: `/office-hours` (challenges the idea, writes a design doc) → `/autoplan` (CEO, design and eng reviews of the plan) → build → `/review` → `/qa` (real browser) → `/gstack-ship` (review panel, tests, PR with evidence).
- `/office-hours` has a hard gate: no code, only a design doc. It has a startup mode (six forcing questions about demand) and a builder mode (side projects).
- It measures its own skills against a plain prompt and deletes losers (`/cso` and `/investigate` were cut). The review panel caught 78.9% of planted bugs versus 42.2% for a plain read, at about 2.4x the cost.
- A destructive-command guard hook (caught 98.1% of destructive commands in a replay).
- Cross-model second opinions are built into review and planning.
- `ETHOS.md`: "boil the lake" completeness, but with the smallest diff that covers the requirement.

Weaknesses for us: very heavy (5,700 files, Bun, its own browser daemon, telemetry, state directory, templated SKILL.md files with preambles). Hard to fork and keep in sync.

Take: the loop shape, `/office-hours` question sets, plan-review lenses (CEO, design, eng, devex), the ship checklist, the guard idea, the eval-and-delete discipline.

### pstack
Lauren Tan's (poteto) rigor kit from Cursor.

Strengths:
- One entry point, `/poteto-mode`, matches the task to one of 22 playbooks (bug fix, perf, feature, refactor, prototype, visual parity, babysit a PR, autonomous run, session pickup, pause safely, multi-phase plan) and copies the steps into a todo list.
- Principles as small, separately loadable skills: laziness protocol, foundational thinking, fix root causes, guard the context window, never block on the human, sequence verifiable units, build the lever.
- `unslop`: numbered rules to strip AI tells from prose. Useful for docs, PRs, commit messages.
- Multi-model by design: model roles per task, a review panel across models, `arena` for bakeoffs.
- `worker.md` handed to every subagent so rules survive delegation.

Take: the router-plus-playbooks structure, the principle skills, `unslop`, the worker kickoff pattern, session pickup and pause playbooks.

### mattpocock/skills
Small, composable skills for "real engineering, not vibe coding".

Strengths:
- `grilling` / `grill-me`: interview the user as a design tree, asking the whole frontier of decisions per round with a recommended answer for each. His most popular skill.
- `grill-with-docs` and `domain-modeling`: build a shared language in `GLOSSARY.md` plus ADRs, so agents use one word instead of twenty.
- Planning chain: `to-spec` → `to-tickets` (tracer-bullet tickets with blocking edges) → `implement` / `implement-spec` (parallel implementers across the ready frontier) → `code-review` (standards and spec as two parallel sub-agents).
- `tdd`, `diagnosing-bugs`, `prototype`, `codebase-design` (deep modules), `improve-codebase-architecture`, `handoff`, `retro`, `pr`.
- Clear split: user-invoked skills orchestrate; model-invoked skills hold reusable discipline. User-invoked never calls user-invoked.
- `SCOPE.md` and `.out-of-scope/`: a written bar for what gets in.

Take: most of it. This is the best base layer: small files, any model, easy to adapt.

## Design

### Emil Kowalski skills
Animation and interaction polish from Vercel and Linear experience.

Strengths: an animation decision framework (should it animate, by how often users see it), easing and duration rules, review output as a Before / After / Why table, `ui-cheatsheet.md` and `performance-cheatsheet.md`, focused skills (`animate`, `review-animations`, `choreograph`, `gestures`, `fix-layout-shift`, `pick-ui-library`, `apple-design`, `animate-expo` for React Native).

Take: `emil-design-eng`, the review skills, both cheatsheets, `pick-ui-library`, and the Expo skill if mobile is in scope.

### Impeccable
A design vocabulary and quality bar for UI.

Strengths:
- `PRODUCT.md` (who, what, constraints) and `DESIGN.md` (visual system) context files that every command reads.
- 24 verbs: `bolder`, `quieter`, `distill`, `typeset`, `layout`, `colorize`, `polish`, `harden`, `critique` (scored UX review), `audit` (a11y, perf, theming, responsive, ranked P0 to P3), `shape` (plan UX before code).
- A deterministic slop detector (62 rules, no LLM) usable as a CLI, in CI, and as a hook on every UI edit.
- Live mode: pick an element in the browser and cycle variants.

Take: the command vocabulary, `PRODUCT.md` / `DESIGN.md` convention, critique and audit rubrics. Use the detector CLI as an external tool (`npx impeccable detect`) rather than vendoring it.

### taste-skill
Anti-slop builder for marketing and company websites.

Strengths: nine house rules (one section per screen, real photos, no image captions, equal edges), large reference library (copy voice, sections, motion, effects, icons), a starter design system, and a browser-based finish gate run as a Stop hook at four breakpoints.

Overlap: it competes with Impeccable. Taste-skill builds landing pages from scratch; Impeccable improves existing app UI.

Take: house rules, copy references (`copy-tells`, `copy-voice`), section library, and the finish-gate idea. Use it whole only for marketing sites.

### Playwright CLI
Browser automation for coding agents.

Strengths: more token-efficient than Playwright MCP (no tool schemas or accessibility trees in context), named sessions, headed mode, a dashboard to watch agents, `playwright-cli install --skills` to drop a skill into `.claude/skills` or `.agents/skills`.

Take: as the one shared "eyes" tool for QA, visual checks and design review, in place of gstack's own browser daemon.

## Efficiency

### Graphify
Turns a codebase into a queryable knowledge graph.

Strengths: local tree-sitter parse with no LLM cost for code; `graphify query`, `path`, `explain`; every edge tagged `EXTRACTED` or `INFERRED`; `GRAPH_REPORT.md` overview; hooks on Claude Code and Gemini CLI nudge the agent to query the graph before grepping.

Take: as an optional tool for large repos. It needs Python (`uv tool install graphifyy`). Not worth it for small projects.

### Ponytail
"Lazy senior dev" mode: the smallest complete change.

Strengths: a short decision ladder (does it need to exist → reuse in codebase → stdlib → installed dependency → one line → minimum code); never cuts validation, error handling, security or accessibility; ends replies with what was skipped and the risks; measured -53% code, -45% tokens, and more tests on risky logic. Levels lite, full, ultra. Has `review`, `audit` and `debt` companions.

Take: the core rules as an always-on part of the base instructions. It overlaps with pstack's laziness protocol and gstack's "smallest diff"; one version should win.

## Other

### Coolify
A self-hosted Heroku / Vercel alternative. It is a deployment target, not a skill pack. Agent access is through its REST API, CLI and MCP server.

Take: a small `deploy-coolify` skill that knows your server and uses the Coolify CLI or MCP, if you self-host.

### Archify
Turns descriptions or real code into interactive HTML diagrams (architecture, sequence, data flow, ERD, state, timeline, and more), plus one-page explainers and PR walkthroughs.

Strengths: validated diagram JSON, traces repository evidence for code-backed diagrams, code-analysis mode for coupling and cycles, dark and light themes, export to image, SVG or video.

Take: as the visual output for planning and architecture docs. Needs Node.

## Cross-cutting patterns worth adopting

1. **One router entry point** (pstack `poteto-mode`, matt `ask-matt`, impeccable `/impeccable`) so you don't need to remember 60 names.
2. **Context files in each project**: `PRODUCT.md`, `DESIGN.md`, `GLOSSARY.md`, ADRs, a design doc from planning.
3. **Gated planning before code**: office hours / grilling, then spec, then tickets.
4. **Cross-model review**: gstack and pstack both get measurable gains from a second model. Claude and Gemini fit this directly.
5. **Deterministic checks over prose rules** where possible: guard hook, slop detector, browser finish gate.
6. **Evaluate and delete**: keep a skill only if it beats a plain prompt.
7. **Small, model-invoked discipline skills** plus a few user-invoked orchestrators.

## Portability across agents

All eleven use the open `SKILL.md` format (a folder with a `SKILL.md` that has `name` and `description` frontmatter). Claude Code, Gemini CLI, Codex, Cursor and Copilot all load that format. What does not travel:

| Claude-specific piece | What happens on Gemini CLI |
|---|---|
| Frontmatter beyond `name` and `description` (`allowed-tools`, `disable-model-invocation`, `argument-hint`, `hooks:`) | Ignored. gstack strips everything else for Gemini. A skill meant to run only when you type it may auto-trigger. |
| Tool names in skill text (`AskUserQuestion`, `Agent`/`Task`, `Bash`, `Read`, `Edit`) | Gemini names them `ask_user`, `invoke_agent`, `run_shell_command`, `read_file`, `replace`. gstack and pstack ship a glossary that maps the names. |
| `$CLAUDE_PLUGIN_ROOT`, `$CLAUDE_SKILL_DIR`, `.claude/` paths, `CLAUDE.md` | Not set or not read. Gemini uses `~/.gemini/skills` and `GEMINI.md`. |
| Hooks (`PreToolUse`, `Stop`, `SubagentStart`) | Gemini CLI has hooks, but with different events and config. gstack rates its safety hooks on Gemini as advisory, not enforced. |
| Plugins and marketplaces (`/plugin install`) | Claude only. Gemini uses extensions (`gemini-extension.json`) or `gemini skills install`. |

| Repo | Portability | Notes |
|---|---|---|
| mattpocock/skills | High | Plain prose. Says "sub-agent", not a tool name. Official Gemini install command. |
| Emil Kowalski | High | Pure knowledge, no tools or hooks. |
| Ponytail | High | Core rules are prose. Ships a Gemini extension. Hooks (always-on mode, subagent injection) are per host. |
| Archify | High | Skill plus a Node CLI. Works anywhere with a shell. |
| Playwright CLI | High | A CLI. Any agent with a shell. |
| Graphify | High | Python CLI. Gemini hooks supported. Can use a Gemini API key for extraction instead of subagents. |
| Impeccable | Medium-high | Ships per-host copies (`.gemini/skills/` included). Detector CLI is portable. Design hooks only on some hosts. |
| taste-skill | Medium | Skill is portable, but its finish gate runs as a Claude `Stop` hook. On Gemini you run `gate.mjs` by hand. |
| gstack | Medium | Gemini CLI is "experimental" tier. Its multi-agent review panel is turned off on Gemini. Guard hooks are advisory. Needs Bun. |
| pstack | Low-medium | Written for Cursor. Claude Code works through an adapter table. No Gemini CLI adapter. |
| Coolify | n/a | A platform. Reached through its CLI or MCP server from any agent. |

## Subagents

Both Claude Code (`Agent` tool, `.claude/agents/*.md`) and Gemini CLI (`invoke_agent`) can start subagents. Two limits matter:

1. **A subagent runs on its parent's vendor.** Claude Code's `Agent` tool accepts only Claude models, so pstack drops its Gemini panel seat in Claude Code. To get a Gemini opinion from Claude, shell out to the other CLI. gstack does this with `codex exec` and `claude -p`; the same works with `gemini -p`.
2. **Subagents do not inherit skills or session rules.** pstack starts every brief with "Read worker.md first". Ponytail uses a `SubagentStart` hook to inject its rules.

Subagent patterns found:

| Pattern | Source | What it does |
|---|---|---|
| Parallel isolated reviewers | matt `code-review`, impeccable `critique`, gstack review army | Two or more reviewers that never see each other's output, then one synthesis. |
| Fresh implementer per ticket | matt `implement-spec` | One subagent per ticket in its own worktree, run across the ready frontier, merged by a merger subagent, then reviewed. |
| Exploration subagent with shared notes | matt `implement-spec`, pstack | One agent explores and writes notes to a file; implementers get file paths instead of pasted context. |
| Arena | pstack `arena` | N candidates on the same brief, a judge from another vendor scores against a rubric, the best base gets the strongest parts of the others. |
| Swarm verification | pstack `swarm` | Several verifiers check one result. |
| Cross-model second opinion | gstack, pstack | A different vendor's model reviews the plan or diff. Measured gain in gstack. |
| Worker brief | pstack `worker.md` | Rules every subagent reads first: autonomy limits, PR format, what to stop for. |
| Fallback without subagents | impeccable, graphify | Run the steps in sequence and say the run was degraded. |
| Recursion limits left to the harness | matt `.out-of-scope` | Skills do not add depth guards. |
