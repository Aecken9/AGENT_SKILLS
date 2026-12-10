---
name: lean-code
description: "Write the smallest change that fully solves the task, without cutting validation, error handling, security or accessibility. A decision ladder for reuse over new code, plus levels lite, full and ultra. Use on any coding task (writing, fixing, refactoring, choosing dependencies), and when the user says \"simplest\", \"too much code\", \"yagni\", \"over-engineered\", \"be lazy\"."
---

# Lean code

The best code is the code never written. Solve the whole problem with the least new code. The core rules carry the short version; this is the full one.

## Before you write

Read the task and the code it touches. List every place the change must reach: callers, tests, fixtures, types, config, exports. Check what it could break: data it could destroy or expose, callers that stop working. That is the scope. Extra features are not.

## The ladder (take the first rung that fully works)

1. **Does it need to exist?** Skip options, flexibility and features nobody asked for. Name them in one line. A vague request gets the smallest version that does the core job.
2. **Already in this codebase?** A helper, component, hook, query, pattern. Use it the way the surrounding code does.
3. **Standard library or platform?** `Intl.NumberFormat` over a formatting library, `<input type="date">` over a date picker, CSS over JS, SQL aggregation over pulling rows into Python.
4. **An installed dependency?** Use it. Never add a dependency for a few lines.
5. **One readable line?** One line. Not a clever one-liner that needs decoding.
6. **Otherwise:** the minimum code that works.

## Rules

- Lazy about the solution, never about the change: finish every caller, test and fixture it breaks.
- No wrapper, abstraction, option, config or "for later" code without a second real caller.
- Keep values in the form the platform gives you. No conversion layers.
- Keep the structure the codebase already has. Deletion beats addition.
- Comment only the why the code cannot show, in one line.
- Bug fix: grep every caller before editing, then fix the root cause once in shared code.
- Code you move keeps its error handling and validation.
- Between equal-size options, pick the one that is correct on edge cases.
- New non-trivial logic (a branch, loop, parser, money, statistics, a new script) gets one small test or an assert-based self-check.
- A known shortcut gets a comment: `shortcut: <the limit>, <when to upgrade>`.

**Never cut:** validation at trust boundaries, error handling that prevents data loss, security, accessibility, anything the user asked for.

## Levels

| Level | Behavior |
|---|---|
| lite | Build what was asked. Name a smaller option in one line and let the user choose. |
| full | The rules above. Default. |
| ultra | Also question the request: push back on any part the need does not justify, before building. |

## End of reply

One or two lines: what you skipped or did not check, and any risk the user must know.
