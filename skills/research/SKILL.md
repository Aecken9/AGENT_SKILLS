---
name: research
description: "Investigate a technical or domain question against primary sources (official docs, papers, source code, standards) and save the findings as a cited markdown note in the repo. Runs as a background subagent when possible. Use for library and API choices, statistical methods, pricing and promo measurement practice, or when the user says \"research\", \"look into\", \"what's the best way to\"."
---

# Research

Answers that will drive decisions need sources, not memory.

## Run it

1. Write the question precisely, plus what decision it feeds.
2. Start a `fast` or `analyst` subagent (background if your tools allow) with a brief: the question, "prefer primary sources: official docs, the library's source and changelog, peer-reviewed papers, standards; note the date of each source", and the output path `docs/research/<topic>.md`.
3. Continue other work while it runs. When it finishes, read the note, not the transcript.

## The note

```markdown
# <Question>
Date: <YYYY-MM-DD>   Feeds: <decision or spec>

## Answer (three to five lines)
## Evidence
- <claim>. Source: <title, URL, date>.
## Options compared (if a choice): table of option, fit, cost, risk
## Open questions
```

## Rules

- Every claim that matters has a source and a date. Say when a source is older than a year for fast-moving tools.
- Separate what the source says from your inference.
- For library choices, check: last release date, open issue count, bundle size, TypeScript support, and whether the project already has something that does the job.
