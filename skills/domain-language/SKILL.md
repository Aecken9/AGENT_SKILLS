---
name: domain-language
description: "Build and enforce a shared project vocabulary in GLOSSARY.md, challenge vague or overloaded terms, stress-test them with edge cases, and record hard decisions as short ADRs. Use when new domain terms appear, names in code disagree, a metric or concept is ambiguous (what counts as a promo, a test, incremental), or the user says \"define\", \"what do we call\", \"glossary\"."
---

# Domain language

One word for one thing, used the same way in conversation, specs, code and UI. It cuts tokens, bugs and confusion.

## GLOSSARY.md format

```markdown
# Glossary

**Incremental margin**: gross margin in the promo period minus the margin the baseline predicts without the promo. Not revenue. Code: `incrementalMargin`.
**Baseline**: the predicted outcome without the treatment, from the method recorded in docs/decisions/0003-baseline-method.md.
_Avoid_: "lift" alone (say revenue lift or margin lift).
```

One or two lines per term: the definition, what it is not, the code name if it differs.

## When you meet a term

1. Check `GLOSSARY.md`. If it is there, use it exactly, in prose and in code names.
2. If it is missing or fuzzy, propose a definition and test it against edge cases out loud: "Does a buy-one-get-one count as a promo? A loyalty discount? A price drop that lasts six months?"
3. Ask the user only to settle the edge cases that change the meaning. Then write the entry.
4. If code uses a different name for the same thing, list the renames; do them in a separate commit when the user agrees.

## Decision records

Hard-to-reverse choices (a metric definition, the baseline method, storage, a public API) go in `docs/decisions/NNNN-<title>.md`:

```markdown
# NNNN <Title>
Date: <YYYY-MM-DD>  Status: accepted
## Context
## Decision
## Alternatives considered
## Consequences
```

Under 30 lines. Link it from the glossary entry it affects.
