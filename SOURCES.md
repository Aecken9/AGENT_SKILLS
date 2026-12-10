# Sources

AGENT_SKILLS rewrites ideas from these projects in one voice. No files are copied verbatim. All are MIT or Apache-2.0 licensed. The survey behind these choices is in [docs/research/source-repos.md](docs/research/source-repos.md).

| Project | License | What this library takes from it | Where |
|---|---|---|---|
| [gstack](https://github.com/garrytan/gstack) (Garry Tan) | MIT | Idea → plan → build → review → QA → ship loop; premise-challenging office hours; multi-lens plan review; cross-model outside review via the other CLI; destructive-command guard; ship checklist; deleting skills that lose to a plain prompt | go, frame, plan-review, second-opinion, qa, ship, scripts/guard.js, improve-skills |
| [pstack](https://github.com/cursor/plugins/tree/main/pstack) (Lauren Tan) | MIT | One router with playbooks; principles as small rules; worker brief that every subagent reads; arena with a cross-vendor judge; unslop writing rules; model roles instead of model names | go, core/WORKER.md, arena, unslop, config/models.conf |
| [mattpocock/skills](https://github.com/mattpocock/skills) (Matt Pocock) | MIT | Grilling as a decision tree with recommended answers; shared language in a glossary plus ADRs; spec → tickets → implement chain; parallel implementers per ticket in worktrees; two-axis parallel code review; TDD and debugging loops; deep modules; recursion limits left to the harness | frame, domain-language, spec, tickets, build, review-code, tdd, debug, codebase-design, prototype, research |
| [emilkowalski/skills](https://github.com/emilkowalski/skills) (Emil Kowalski) | MIT | Animation decision framework; easing, duration and origin rules; Before/After/Why review table; UI and performance cheatsheet items | motion, dashboard-design references |
| [Impeccable](https://github.com/pbakaus/impeccable) (Paul Bakaus) | Apache-2.0 | PRODUCT.md and DESIGN.md context files; steering verbs (polish, quieter, bolder, distill, typeset, layout, colorize, harden); critique plus audit as isolated parallel reviewers with P0–P3 ranking; the `impeccable detect` CLI | dashboard-design, design-review, templates/project |
| [taste-skill](https://github.com/Leonxlnx/taste-skill) (Leonxlnx) | MIT | Anti-template house rules; checking every build in a real browser at several widths before calling it done | dashboard-design, design-review, qa |
| [Ponytail](https://github.com/dietrichgebert/ponytail) (Dietrich Gebert) | MIT | The smallest-complete-change ladder, "never cut" list, lite/full/ultra levels, closing line on what was skipped | core/AGENTS.md, lean-code |
| [Playwright CLI](https://github.com/microsoft/playwright-cli) (Microsoft) | Apache-2.0 | Token-efficient browser control for agents, named sessions | qa, design-review, arena |
| [Graphify](https://github.com/Graphify-Labs/graphify) | Apache-2.0 | Code knowledge graph queried instead of grepping | codebase-map |
| [Archify](https://github.com/tt-a1i/archify) | Apache-2.0 | Interactive, code-backed diagrams | diagram |

Coolify was reviewed and left out: it is a deployment platform, not a skill set. A deploy skill can be added if you adopt it.
