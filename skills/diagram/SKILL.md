---
name: diagram
description: "Turn a plan, system, data flow, schema, sequence, state machine or timeline into an interactive HTML diagram with Archify (or a Mermaid diagram in markdown when a quick inline picture is enough). Can trace a real repository to draw code-backed architecture. Use for specs and plans with more than three moving parts, architecture explanations, data pipelines, ERDs, PR walkthroughs, or when the user says \"diagram\", \"draw\", \"visualize the architecture\", \"show me how this flows\"."
---

# Diagram

A picture of the structure beats paragraphs about it, and catches gaps in the plan.

## Choose the tool

- **Mermaid in markdown** for quick inline pictures in a spec or PR: flowchart, sequence, ER, state. No install. Keep under ~15 nodes.
- **Archify** for anything shared, explored or presented: interactive HTML with themes, zoom, and export, ten diagram types (architecture, workflow, sequence, data flow, lifecycle/state, ERD, class, tree, timeline, waterfall), and code-backed diagrams traced from the repo.

## Archify

Archify is a Node package plus a skill (Apache-2.0, github.com/tt-a1i/archify). Install once, with the user's yes:

```bash
npx -y skills@latest add https://archify.si --skill archify --global
```

The installer asks which agents to install for: pick Claude Code and Gemini CLI. That adds the full `archify` skill, which owns the details from then on. Then:

1. Say what the diagram must show and for whom, in one line.
2. For a code-backed diagram, point it at the specific paths, not the whole repo.
3. Output goes in `.archify/<type>-<slug>-<timestamp>/`. Move the final HTML to `docs/plans/<slug>/` (or `docs/diagrams/`) and link it from the spec.

If Archify is not installed and the user does not want it, use Mermaid.

## What makes a good diagram

- One question per diagram ("how does a filter change reach the chart?"), not everything at once.
- Label edges with what flows (data, events, calls), not just arrows.
- Mark trust boundaries and external systems.
- Name things exactly as `GLOSSARY.md` and the code do.
