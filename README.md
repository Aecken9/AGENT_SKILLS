# AGENT_SKILLS

One skill library for Claude Code and Gemini CLI. Both agents load the same rules, the same skills and the same project files, so you can switch between them mid-project. One command (`/go`) runs a whole job, starting the right skills and subagents; every skill can also be called on its own or picked up automatically when it fits.

Built for data products: interactive decision dashboards, promo ROI and pricing analysis, on Next.js, TypeScript, Tailwind and Python.

## Install

Needs Git and Node 20+, plus Claude Code, Gemini CLI and/or Antigravity (T3 Code's Google provider).

```bash
git clone https://github.com/aecken9/agent_skills.git ~/AGENT_SKILLS
```

```bash
~/AGENT_SKILLS/scripts/install.sh --guard
```

```bash
~/AGENT_SKILLS/scripts/doctor.sh
```

`install.sh` links every skill into `~/.claude/skills` and `~/.gemini/skills`, writes the six subagents into `~/.claude/agents` and `~/.gemini/agents`, and adds a marked block to `~/.claude/CLAUDE.md` and `~/.gemini/GEMINI.md` that imports the core rules. `--guard` adds a hook that stops destructive shell commands (see Safety). It never overwrites your own files, and `--uninstall` removes everything it added. Restart the CLIs, and T3 Code, afterwards. T3 Code runs the CLIs underneath, so it picks all of this up.

Then set your exact Gemini model ids in `config/models.conf` (see Models) and run `doctor.sh --live` once to confirm every role answers.

In each project, run `/setup-project` once. Then open `gemini` in that folder once and trust it: Gemini will not run headless in an untrusted folder, and `dispatch.sh` needs that.

### In T3 Code

T3 Code drives the CLIs installed on your machine, so the install above is all it needs. A few T3 specifics:

- **Providers.** Set up Claude and Antigravity on T3's Welcome page (or Settings → Providers). In T3, Google models run on Antigravity. `install.sh` also links the skills into `~/.gemini/antigravity-cli/skills` (`--antigravity`). Antigravity reads the core rules through each project's `AGENTS.md`, which `/setup-project` writes. Gemini CLI is optional: add it as an ACP provider if you want it as well.
- **Calling skills.** Type `$go` (or pick it from the `/` menu). Any skill works the same way: `$dashboard-design`, `$review-code`.
- **Subagents.** Inside T3 the orchestrator uses T3's `delegate_task` for every role, so one Claude thread can start Antigravity workers and the reverse. Builders get `isolation: "worktree"`. Use `@model` in a prompt to hint a target.
- **Model ids.** Copy the exact ids from T3's model picker into `config/models.conf`, then rerun `install.sh`.
- **Permissions.** Set new threads to **Auto** or **Auto-accept edits** (Settings → Threads), not the default Full access, so the guard and approval prompts still apply.

### Recommended tools

`doctor.sh` lists what is missing and why. In short:

| Tool | Install | Used by | Why |
|---|---|---|---|
| Playwright CLI | `npm i -g @playwright/cli@latest` | qa, design-review, arena | Lets agents open your app, click through it and take screenshots. Uses fewer tokens than the Playwright MCP server. |
| uv | `curl -LsSf https://astral.sh/uv/install.sh \| sh` | experiment-analysis | Fast, reproducible Python environments for analysis. |
| Graphify | `uv tool install graphifyy` | codebase-map | Optional. A queryable code graph; only worth it on large repos. |
| Archify | `npx -y skills@latest add https://archify.si --skill archify --global` | diagram | Optional. Interactive architecture and data-flow diagrams. |

## Daily use

**Start anything substantial with `/go`.** It reads `docs/STATUS.md`, sizes the job, picks a playbook and runs it: questions only at real decision points, subagents for the hands-on work, checks before anything is called done.

```
/go build a promo scorecard view: incremental margin and ROI per promo, with confidence intervals
/go why does the Q3 margin number on the overview not match the finance export?
/go analyze last month's price test on the beverage category
```

**Or call a skill directly** when you know what you want:

| Stage | Skills |
|---|---|
| Think and plan | `frame` (challenge the idea, write the brief) · `spec` · `plan-review` · `tickets` · `diagram` |
| Build | `build` (parallel builders per ticket) · `tdd` · `lean-code` · `prototype` · `codebase-design` |
| Dashboards and design | `dashboard-design` · `design-review` · `motion` · `arena` (compare several design directions) |
| Data | `experiment-analysis` · `research` |
| Check and ship | `review-code` · `qa` · `second-opinion` · `ship` |
| Fix | `debug` |
| Context | `setup-project` · `handoff` · `domain-language` · `codebase-map` · `unslop` |
| Improve this library | `improve-skills` |

Agents also load skills on their own when the task matches a skill's description, for example `dashboard-design` when you ask for a chart, or `debug` when a number is wrong.

**Switching between Claude and Gemini:** run `/handoff` in the agent you are leaving, then `/handoff` (or `/go`) in the other. Both read and write the same `docs/STATUS.md`, plans and tickets.

## Models and roles

Skills ask for a role, never a model. `config/models.conf` maps each role to a vendor and model:

```
orchestrator: claude opus
builder:      claude sonnet
fast:         gemini gemini-4-hydrogen
reviewer:     gemini gemini-4-neon
judge:        gemini gemini-4-neon
designer:     claude opus
analyst:      claude opus
```

To move a role to another model or vendor, edit its line and rerun `install.sh`. Keep `reviewer` and `judge` on a different vendor from `builder`: a second vendor catches mistakes the first one misses. The two Gemini ids above are a guess at your Hydrogen and Neon models; check them with `/model` in Gemini.

## How subagents work

```
you ── /go ──> orchestrator (your current CLI session)
                 │  plans, routes, merges, synthesizes; writes briefs to .agent-work/briefs/
                 ├─ same-vendor role ──> native subagent (as-builder, as-explorer, ...)
                 └─ other-vendor role ─> scripts/dispatch.sh <role> --brief <file>
                                           runs `claude -p` or `gemini -p` headless
every worker: reads core/WORKER.md first · never asks you questions · never starts subagents
              · never pushes or deploys · ends with a fixed report block
```

Both CLIs block subagents from starting their own subagents, so all fan-out happens in the orchestrator. Work moves between agents as file paths (plans, notes in `.agent-work/`), not pasted text, which keeps every context window small. Parallel builders each get their own git worktree, so they never edit the same checkout.

`dispatch.sh` runs read-only unless called with `--write`. `dispatch.sh --roles` prints the role table.

## Safety

- **Rules** (in `core/AGENTS.md`): agents commit freely, but ask before pushing, deploying, opening PRs, deleting what they did not create, resetting history, migrating or writing real data, or spending money.
- **Guard hook** (`--guard`): checks every shell command before it runs. Catastrophic commands (`rm -rf ~`, disk formatting, force-pushing main) are blocked outright. Risky ones (push, deploy, `reset --hard`, `DROP TABLE`, recursive delete, migrations, `curl | sh`) need your yes. Claude shows its normal approval prompt for these; Gemini hooks cannot prompt, so on Gemini the agent is told to ask you and rerun with `AGENT_GUARD_OK=1` once you agree. Test it: `node scripts/guard.js --check "git push --force origin main"`.

## Layout

```
core/AGENTS.md        rules every session loads (short on purpose: it costs tokens every time)
core/WORKER.md        rules every subagent reads first
config/models.conf    role -> vendor and model
agents/               the six subagent roles; install.sh generates the Claude and Gemini versions
skills/<name>/        one folder per skill: SKILL.md plus optional references/
scripts/              install, doctor, dispatch, guard, validate
templates/project/    files setup-project copies into a project
tests/                run tests/run.sh
docs/research/        the survey of source repositories this library draws from
```

## Changing the library

Use `/improve-skills` to write or edit a skill in the house format, run a retro after a bad session, or test whether a skill beats a plain prompt. Keep skills portable: frontmatter with only `name` and a quoted `description`, plain verbs instead of tool names, roles instead of models. Run `tests/run.sh` before committing, then `scripts/install.sh` to link new skills.

## Credits

Ideas and patterns come from gstack, pstack, Matt Pocock's skills, Emil Kowalski's skills, Impeccable, taste-skill, Ponytail, Playwright CLI, Graphify and Archify. See [SOURCES.md](SOURCES.md).
