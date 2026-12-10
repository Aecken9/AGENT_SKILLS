---
name: frame
description: "Think a product, feature or dashboard through before any code. Challenges the premise, interviews the user as a tree of decisions (whole frontier per round, each with a recommended answer), and writes a one-page brief the later skills read. Use for \"I have an idea\", \"help me think this through\", \"is this worth building\", \"grill me\", a new dashboard or product area, or any request whose scope is still unclear."
---

# Frame

Understand the problem before proposing a solution. **Hard gate: no code, no scaffolding.** The only output is a brief.

## 1. Gather facts yourself

Read `PRODUCT.md`, `docs/STATUS.md`, `GLOSSARY.md`, recent briefs in `docs/plans/`, and `git log --oneline -20`. Facts are your job: if a question needs a fact from the code, the data or the web, look it up (start an explorer subagent for anything broad). Decisions are the user's.

## 2. Challenge the premise

Before any questions about features, state back in two or three sentences:
- the problem as you understand it, and who has it;
- the narrowest version that would still be worth having;
- one way the framing might be wrong (a different problem underneath, a simpler existing answer, a user who would not care).

## 3. Interview as a decision tree

Map the work as a tree: every decision branches into decisions that depend on it. The **frontier** is every decision whose prerequisites are settled. Ask the whole frontier in one round, numbered, each with your recommended answer and the reason. Word each so "yes" accepts your recommendation. Wait for answers, recompute the frontier, ask the next round. A question that depends on another open question waits for a later round.

Format each question:

```
Q1. <title>: <question, with options if discrete>
→ Recommended: <answer>, because <reason>.
```

Stop when the frontier is empty: every branch visited, every fact looked up, nothing silently assumed.

## Question banks

Pick the bank that fits. Skip what the user already answered.

**Product**: Who exactly uses this, and what are they doing today instead? What would make them pay or switch? What is the smallest version that proves it? What does success look like in numbers, and by when? What would make you stop?

**Dashboard mode**: What decisions does this view support, and who makes them? How often do they look (daily glance, weekly review, one-off investigation)? What is the single question the top of the view must answer in five seconds? What comparison makes a number meaningful (vs target, vs last period, vs control group)? What action follows each answer? What data exists, at what grain and freshness, and what is missing?

**Data and experiments**: What decision rides on the result? Which metric decides it, defined exactly? What is the counterfactual? What would change the decision?

**Engineering**: What already exists that this touches? What must never break? What is the data shape at the center? What are the trust boundaries?

## 4. Write the brief

Save to `docs/plans/<slug>/brief.md` (slug: short, kebab-case):

```markdown
# <Title>
Status: draft | approved   Date: <YYYY-MM-DD>

## Problem
## Users and the decisions they make
## Smallest valuable version
## Success measure (number and date)
## Decisions made (one line each, with the reason)
## Out of scope
## Open risks
## Kill or continue test (a falsifiable check and its date)
```

Add new domain terms to `GLOSSARY.md`. Update `docs/STATUS.md`. Show the user the brief and ask for approval. On approval set `Status: approved`. The next step is **spec**.
