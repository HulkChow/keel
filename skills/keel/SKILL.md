---
name: keel
description: Drive a feature from idea to delivery using the keel three-phase cyclic workflow. Use when starting a new feature/idea, when asked to "run the workflow", "keel", or "go from idea to delivery", or when you need to coordinate define -> build -> accept across the management and execution layers.
allowed-tools: Read, Write, Edit, Bash, Grep, Glob, AskUserQuestion, Task, Skill
triggers:
  - keel
  - run the workflow
  - from idea to delivery
  - full workflow
  - define build accept
---

# keel — GSD middle-layer orchestrator

## START HERE — do this the moment this skill loads

When this skill is invoked, your **first and only next action** is to begin Phase 1:

```
Skill(skill: "phase-define")
```

Do this **before** anything else. Specifically, when invoked you MUST NOT:

- ❌ write, edit, or scaffold any product code;
- ❌ summarize, paraphrase, or explain this workflow back to the user;
- ❌ ask "what do you want to build?" as a substitute for running Phase 1 (phase-define handles intake);
- ❌ respond conversationally and wait.

If the user gave a feature/idea, carry it into `phase-define`. If they gave nothing,
`phase-define` will drive the intake — still invoke it, do not improvise your own questions.

This is a skill that **acts**, not a document that describes. The rest of this file is
reference for *how* the phases connect — it is not a substitute for invoking them.

## The Iron Rule (hard gate)

**DO NOT WRITE PRODUCT CODE UNTIL A SPEC EXISTS AND THE USER HAS APPROVED IT.**

Treat this as a gate, not a guideline. Before any Write/Edit of product code, confirm an
approved `spec.md` exists for this cycle. If it does not, stop and go back to Phase 1.
The most common failure is jumping into the editor — building without the spec is building
the wrong thing faster.

## What keel is

You are running the **keel** workflow: a three-phase, cyclic process that
connects a **management layer** (gstack: CEO / PM / Architect / QA judgment) to an
**execution layer** (superpowers: brainstorming, TDD, verification, debugging) through
a **GSD middle layer** (this skill + its phase skills + artifact templates).

GSD's job is translation: turn a fuzzy idea into a clear **spec**, the spec into
concrete **tasks** with full context, and the result back into an **acceptance** record.

## Cross-cutting rules (Karpathy)

These apply in **every** phase. They ship vendored in-repo, so always defer to
`/karpathy-guidelines` (or apply them directly):

1. **Think Before Coding** — understand the problem and the existing code before changing anything.
2. **Simplicity First** — the right amount of complexity is the minimum that solves the current task.
3. **Surgical Changes** — change only what the task requires; no opportunistic refactors.
4. **Goal-Driven Execution** — every action serves the stated goal; stop when the goal is met.

## Artifacts

Artifacts are managed by **OpenSpec**. One cycle = one OpenSpec *change*; its
artifacts live under `openspec/changes/<slug>/`. The `keel-gsd` schema defines the
artifact DAG (`spec → handoff → tasks → acceptance`, with code-writing as `apply`).
Templates and per-artifact instructions come from `openspec instructions`, not from
copying `templates/` by hand.

| Artifact        | OpenSpec id  | Produced in | Purpose                                            |
| --------------- | ------------ | ----------- | -------------------------------------------------- |
| `spec.md`       | `spec`       | Phase 1     | Problem, users, core features, priorities, design criteria |
| `handoff.md`    | `handoff`    | GSD bridge  | Spec → tasks contract: context, constraints, acceptance criteria |
| `tasks.md`      | `tasks`      | Phase 2     | Concrete, ordered, verifiable build tasks          |
| `acceptance.md` | `acceptance` | Phase 3     | Spec-vs-implementation record, scope-creep flags   |

## State model — two layers

keel state is the combination of two mechanisms; keep them distinct:

1. **OpenSpec DAG (soft sequencing).** The `keel-gsd` schema topologically orders
   the artifacts. `openspec status` reports each artifact as `done` / `ready` /
   `blocked` (by `missingDeps`). This tells you *which phase is enabled next* — it is
   an enabler, not an enforcer.
2. **keel Iron-Rule gate (hard).** The `.keel/active` marker + the `keel-spec-gate.js`
   PreToolUse hook is the one HARD gate: while the marker exists, product-code edits
   are blocked. `phase-define` arms the marker at Phase 1 start and removes it only
   when the user approves `spec.md`. OpenSpec sequencing alone does **not** enforce
   the Iron Rule — this hook does.

Query state, never guess it:

```bash
openspec status --change <slug> --schema keel-gsd --json
openspec instructions <artifact> --change <slug> --schema keel-gsd --json
```

### Optional worktree isolation

A cycle may optionally run inside a **dedicated git worktree** on a slug-derived branch
(`keel/<slug>`). This is **opt-in**, offered by `phase-define` at Step 0a only when the
cwd is a git repo; the git mechanics are delegated to superpowers'
`using-git-worktrees`. In worktree mode the `.keel/active` marker and all artifacts live
inside the worktree, so concurrent cycles no longer collide. The worktree is torn down at
cycle close in `phase-accept`. The default remains in-place (no worktree, no branch) when
the operator opts out, the cwd is not a git repo, or superpowers is unavailable.

## The loop

First, **open the cycle as an OpenSpec change** (once, at the start):

```bash
openspec new change <slug> --schema keel-gsd --json
```

Then run the phases in order. **You MUST use the `Skill` tool to invoke each phase
skill** — do not attempt to execute phase instructions from memory. Before each phase,
check `openspec status --change <slug> --schema keel-gsd --json` to confirm the artifact
is `ready` (its deps are `done`); each phase skill pulls its own template + rules via
`openspec instructions <artifact> --change <slug> --schema keel-gsd --json` and writes
its artifact under `openspec/changes/<slug>/`.

1. **Phase 1 — Define direction** → `Skill(skill: "phase-define")`.
   Writes `spec` (and arms `.keel/active`). Output: an approved `spec.md`.
   At Step 0a it may, if opted in inside a git repo, run the cycle in a dedicated
   worktree on branch `keel/<slug>` (delegated to `using-git-worktrees`).
   **Stop and get the user's approval before continuing** — approval removes `.keel/active`.
2. **GSD bridge — Handoff** → `Skill(skill: "gsd-handoff")`.
   Writes `handoff` (context + constraints + acceptance criteria) once `spec` is `done`.
3. **Phase 2 — Build code** → `Skill(skill: "phase-build")`.
   Writes `tasks`, then runs the `apply` step: verified, test-covered code.
4. **Phase 3 — Acceptance** → `Skill(skill: "phase-accept")`.
   Writes `acceptance`. Reviews implementation against the spec; flags scope creep.
   On an accepted verdict, tears down the cycle worktree (if any) and clears `.keel/active`.
5. **Iterate** — acceptance feeds back into Phase 1. Repeat until the spec is met.

## How to invoke the underlying skills

**Always use the `Skill` tool** — never execute phase logic from memory or inline.

- **gstack** (management layer) skills: `Skill(skill: "office-hours")`,
  `Skill(skill: "plan-ceo-review")`, `Skill(skill: "design-review")`.
  The phase-define skill orchestrates these.
- **superpowers** (execution layer): `Skill(skill: "brainstorming")`,
  `Skill(skill: "verification-before-completion")`, `Skill(skill: "systematic-debugging")`.
- If a dependency is **missing**, warn the user and fall back to the inline guidance in
  the relevant phase skill — do not silently skip the phase's intent.

Check availability before relying on a dependency:

```bash
command -v openspec >/dev/null && echo "openspec present" || echo "openspec MISSING"
ls ~/.claude/skills/gstack 2>/dev/null && echo "gstack present" || echo "gstack MISSING"
```

If the `openspec` CLI is missing, fall back to copying `templates/` into
`docs/keel/<YYYY-MM-DD>-<slug>/` by hand and tracking phase state manually — the
two-layer Iron-Rule gate (`.keel/active`) still applies.

## Delegation

Phase 2 build tasks are independent units of work — dispatch them to subagents with the
`Task` tool (route code to an executor; use a stronger model for architectural work).
Keep authoring and verification in **separate passes**: never let the agent that wrote a
module also be the one that signs off on it.
