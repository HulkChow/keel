---
name: phase-build
description: Phase 2 of the keel workflow — build code. Use after a handoff exists to plan the technical approach (brainstorming), implement with TDD and verification-before-completion, and root-cause any bugs (systematic-debugging). Produces tasks.md and verified, test-covered code.
allowed-tools: Read, Write, Edit, Bash, Grep, Glob, Task
triggers:
  - phase build
  - build code
  - implement the spec
---

# Phase 2 — Build code (execution layer)

Goal: turn the handoff into **verified, test-covered code**. This phase belongs to the
execution layer (superpowers). Read `handoff.md` first — it is your source of truth.

Input: `openspec/changes/<slug>/handoff.md`.
Output: `openspec/changes/<slug>/tasks.md`, plus the code.

Confirm the `tasks` artifact is `ready` (handoff `done`), then pull the task template +
handoff content + rules; the `apply` step gives the code-implementation instructions:

```bash
openspec status --change <slug> --schema keel-gsd --json
openspec instructions tasks --change <slug> --schema keel-gsd --json   # task list
openspec instructions apply --change <slug> --schema keel-gsd --json   # build the code
# write -> openspec/changes/<slug>/tasks.md
```

(CLI missing? Copy `templates/tasks.md` into the fallback cycle dir instead.)

## Step 1 — brainstorming (the "how")

Invoke `/brainstorming` (superpowers) if available; otherwise walk the technical approach:

- Data structures and interfaces.
- Edge cases and failure modes.
- Test strategy — what proves each piece works?

Break the work into **ordered, independently verifiable tasks**. Record them in `tasks.md`,
each with its own acceptance check.

## Step 2 — coding + verification-before-completion

For each task, in order:

1. Implement the smallest slice that satisfies the task (Surgical Changes, Simplicity First).
2. Invoke `/verification-before-completion` (superpowers) or verify inline:
   - **Tests not passing = not done.**
   - **Behavior wrong = not done.**
3. Only then mark the task done in `tasks.md`. Never batch completions.

Dispatch independent tasks to subagents via `Task`. **Keep authoring and verification in
separate passes** — the agent that wrote a module must not be the one that signs it off.

## Step 3 — systematic-debugging (on any bug)

Invoke `/systematic-debugging` (superpowers) if available; otherwise:

- **Find the root cause first.** No fixes without investigation.
- Then fix. Then verify the fix and that nothing regressed.

## Gate

Every task in `tasks.md` is checked off with passing tests and correct behavior. Then
proceed to Phase 3 (acceptance).
