---
name: improve-skills
description: "Improve the AGENT_SKILLS library itself - run a retro on a session to find what went wrong and which skill, rule or tool would have prevented it, write or edit a skill in the house format, and test a skill against a plain prompt so only skills that help survive. Use after a session that went badly, when the user says \"retro\", \"make a skill for this\", \"improve the skill\", \"add this to AGENT_SKILLS\", or \"does this skill even help\"."
---

# Improve skills

Skills are code. They get bugs, drift, and dead weight. Keep only what beats a plain prompt.

## Retro (after a session)

1. List what went wrong or took too long, most costly first: wrong assumptions, repeated mistakes, missing checks, wasted context, user corrections.
2. For each, find the cheapest fix that would have prevented it, in this order:
   a deterministic check (test, lint rule, script, guard pattern) → a project rule in the project's `AGENTS.md` → an edit to an existing skill → a new skill.
3. Propose the top three with the exact change. Apply the ones the user approves.

## Writing or editing a skill

Location: `<AGENT_SKILLS>/skills/<name>/SKILL.md`, plus optional `references/`, `scripts/`, `assets/`.

- **Frontmatter**: only `name` (matches the folder, lowercase and hyphens) and `description`. Other fields break portability between Claude and Gemini.
- **Description** (40 to 1024 characters): what it does, then "Use when…" with the situations and phrases that should trigger it. Agents choose skills from this text alone.
- **Body**: under ~250 lines. Steps in order, rules as short imperatives, a report format at the end. Move long material to `references/` and link it.
- **Plain verbs** for tools ("ask the user", "start a subagent", "run a shell command"). Roles, never model names. `<AGENT_SKILLS>` for paths inside this repo.
- **One job.** If the behavior composes from existing skills, edit the router (`go`) instead of adding a skill.
- If a pipeline skill should call it, add it in bold to the right playbook in `skills/go/SKILL.md`.

Then run `<AGENT_SKILLS>/scripts/validate.sh` and `scripts/install.sh` (the new skill needs linking).

## Testing whether a skill helps

1. Pick 3 to 5 realistic tasks from past sessions where the skill applies.
2. Run each twice in fresh sessions, once with the skill and once with a plain prompt of the same intent. Use `dispatch.sh` to run them headless.
3. Have the `judge` role score the outputs blind against a rubric written before the runs.
4. Keep the skill only if it wins clearly or adds safety. If it loses or ties at higher cost, cut it or merge it into another, and note the result in `docs/research/skill-evals.md`.
