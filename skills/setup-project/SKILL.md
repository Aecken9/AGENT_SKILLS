---
name: setup-project
description: "Prepare a project for AGENT_SKILLS. Adds a shared AGENTS.md that both Claude and Gemini read, plus PRODUCT.md, DESIGN.md, GLOSSARY.md, docs/STATUS.md and the docs/plans and docs/decisions folders, filled in from the code and a few questions. Use once per repo, or when the user says \"set up this project\", \"init\", or a skill needs these files and they are missing."
---

# Set up a project

Templates live in `<AGENT_SKILLS>/templates/project/`. Never overwrite an existing file: merge into it or skip it, and say which.

## 1. Learn the project

Read `package.json`, `pyproject.toml`, the README, the folder layout, existing `CLAUDE.md`, `GEMINI.md` or `AGENTS.md`, and lint and test config. Work out the stack and the commands for dev, test, type check, lint and build.

## 2. Ask only what the code cannot tell you

One round, each with a recommended answer: who the product is for, what decisions they make with it, the brand feel in three words, hard constraints (data sources, hosting, compliance, deadlines).

## 3. Write the files

| File | Content |
|---|---|
| `AGENTS.md` | Stack, commands, conventions, folder map, project-specific rules. Under 80 lines. Keep the template's core-rules line, with `<AGENT_SKILLS>` replaced by the real absolute path: agents without the global import (Antigravity) get the core rules through it. |
| `CLAUDE.md`, `GEMINI.md` | One line each: `@AGENTS.md`, so both agents read the same project rules. If either exists, add the line to it. |
| `PRODUCT.md` | Users, their decisions, the product's promise, constraints. |
| `DESIGN.md` | Visual system: colors, type, spacing, chart palette, component library. Fill from existing CSS or Tailwind config; otherwise leave the template defaults and mark them as defaults. |
| `GLOSSARY.md` | Domain terms found in the code and answers, one line each. |
| `docs/STATUS.md` | Initial status: goal, stage "setup", next step. |
| `docs/plans/`, `docs/decisions/` | Empty folders with a `.gitkeep`. |

Append the lines in `templates/project/gitignore-additions.txt` to `.gitignore` if missing.

## 4. Report

List the files created, merged and skipped, the commands you recorded, and what the user should check in `PRODUCT.md` and `DESIGN.md`. Commit with `chore: set up agent context files`.

Tell the user one manual step: open `gemini` in this folder once and choose to trust it. Gemini will not run headless in an untrusted folder, so Gemini roles called through `dispatch.sh` fail until then. Skip this if no role in `config/models.conf` uses Gemini.
