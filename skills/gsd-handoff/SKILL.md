---
name: gsd-handoff
description: GSD middle-layer bridge between Phase 1 and Phase 2 of the keel workflow. Use after a spec is approved to translate it into a build contract — context, constraints, and acceptance criteria — before any code is written. Produces handoff.md.
allowed-tools: Read, Write, Edit, Grep, Glob
triggers:
  - gsd handoff
  - spec to tasks
  - build contract
---

# GSD bridge — Handoff

The middle layer's core job: **translate** an approved spec into a contract the execution
layer can build against without re-deriving intent. Run this only after `phase-define`
produced a spec the user approved.

Input: `openspec/changes/<slug>/spec.md` (approved).
Output: `openspec/changes/<slug>/handoff.md`.

Confirm the `handoff` artifact is `ready` (spec `done`), then pull its template + the
approved spec content + per-artifact rules from OpenSpec before writing:

```bash
openspec status --change <slug> --schema keel-gsd --json
openspec instructions handoff --change <slug> --schema keel-gsd --json
# write -> openspec/changes/<slug>/handoff.md
```

(CLI missing? Read the approved spec from the fallback cycle dir and copy
`templates/handoff.md` there instead.)

## What a good handoff carries

1. **Clear goal** — one paragraph: what this cycle ships, restated from the spec's priorities.
2. **Complete context** — the files, modules, prior decisions, and domain facts the builder
   needs. The builder should not have to reconstruct what you already know. Link to code.
3. **Constraints** — non-negotiables: tech choices, interfaces to preserve, things NOT to touch.
4. **Acceptance criteria** — concrete, checkable conditions, derived from the spec's core
   features and (if UI) design judgment criteria. Phase 3 will check the implementation
   against exactly these.

## Rules

- Carry over **only** in-scope items. The spec's out-of-scope list stays out of scope.
- Every acceptance criterion must trace back to a spec line. If it doesn't, it's scope creep —
  drop it or send it back to Phase 1.
- Do not specify *implementation* (that is brainstorming's job in Phase 2). Specify *what
  done looks like*, not *how*.

## Gate

Hand `handoff.md` to Phase 2. It is the single source of truth the build phase reads.
