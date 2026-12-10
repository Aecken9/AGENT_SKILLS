---
name: codebase-map
description: "Build a queryable knowledge graph of a large codebase with Graphify (local tree-sitter parsing, no LLM cost for code) and query it instead of grepping - trace how two things connect, explain a concept, get a report of key modules. Use on large or unfamiliar repos before planning, refactoring or investigating, or when the user says \"map the codebase\", \"how does X connect to Y\", \"graphify\"."
---

# Codebase map

On a large repo, agents burn context reading files one by one. A graph answers "what connects to what" in one query.

## When it is worth it

Use it for repos over roughly 300 source files, monorepos, or unfamiliar code you will work in for days. For small projects, explorer subagents with search are enough; skip this skill.

## Setup (once per machine, with the user's yes)

Graphify is a Python CLI (Apache-2.0, github.com/Graphify-Labs/graphify):

```bash
uv tool install graphifyy
```

Do not run `graphify install` for hooks unless the user asks; AGENT_SKILLS's own rules already tell agents when to query the graph.

## Use

1. Build the graph from the repo root: `graphify extract . --code-only`. It parses code locally, needs no API key, and writes `graphify-out/` with `GRAPH_REPORT.md` and `graph.json`. Refresh after changes with `graphify update .`. Add `graphify-out/` to `.gitignore` unless the user wants it committed. (Docs, PDFs and images need a model pass: drop `--code-only` only if the user wants those in the graph.)
2. Read `graphify-out/GRAPH_REPORT.md` for the overview.
3. Query instead of grepping:
   - `graphify query "<question>"` for a scoped subgraph,
   - `graphify path <A> <B>` to trace how two things connect,
   - `graphify explain <concept>`.
4. Edges are tagged `EXTRACTED` (read from source) or `INFERRED` (resolved). Treat inferred paths as leads to verify in code.
5. Pass the graph path to explorer subagents so they query it too.

Rebuild after large changes. If the graph and the code disagree, the code wins.
