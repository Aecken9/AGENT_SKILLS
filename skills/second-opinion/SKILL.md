---
name: second-opinion
description: "Get an independent review of a plan, diff, design or analysis from the other vendor's model (Gemini when you are Claude, Claude when you are Gemini) through dispatch.sh, then reconcile it with your own view. Use for risky diffs, money or statistics, contested designs, before acting on analysis results, or when the user says \"second opinion\", \"ask Gemini\", \"ask Claude\", \"cross-check\"."
---

# Second opinion

Models from different vendors miss different things. A read from the other one is the cheapest bug catch available.

## Run it

1. Decide what to review and through which lens (correctness, method, design, plan gaps).
2. Write the brief to `.agent-work/briefs/second-opinion-<topic>.md`:

```markdown
Goal: <what the work is for>
Review: <paths, or the diff command, e.g. `git diff main...HEAD`>
Context: <paths to spec, brief, GLOSSARY.md>
Lens: <what to look for>
Do not edit files. Write findings to .agent-work/second-opinion-<topic>.md,
each with severity P0-P3, location, the failure scenario, and the fix.
```

3. Pick the role: `reviewer` (or `judge` to settle a disagreement). Check which vendor it runs on with `<AGENT_SKILLS>/scripts/dispatch.sh --roles`. If it is your own vendor, run it anyway and tell the user the read is same-vendor, so they can move the role in `config/models.conf`.
4. Inside T3 Code, send the brief with `delegate_task` (role `review`, target the reviewer's provider and model) and read the result with `task_status`. Elsewhere, run it from the project root:

```bash
<AGENT_SKILLS>/scripts/dispatch.sh reviewer --brief .agent-work/briefs/second-opinion-<topic>.md --out .agent-work/second-opinion-<topic>.reply.md
```

It is read-only by default. It can take several minutes. If the CLI is missing or fails, say so and continue with a same-vendor reviewer subagent instead.

## Reconcile

Compare its findings with yours:
- **Both found it**: high confidence, act on it.
- **Only the other model found it**: verify it in the code yourself. Keep it only if you can confirm it.
- **They disagree on a judgment**: present both views to the user in two lines each, with your recommendation.

Report what the second opinion changed, in a short list. If it changed nothing, say so in one line.
