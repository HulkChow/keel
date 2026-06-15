---
name: phase-accept
description: Phase 3 of the keel workflow — acceptance. Use after the build to review implementation against the spec with CEO + QA eyes, flag scope creep, and verify the core flow and edge cases. Produces acceptance.md and feeds the next cycle.
allowed-tools: Read, Write, Edit, Bash, Grep, Glob, Task
triggers:
  - phase accept
  - acceptance
  - qa review
  - review against spec
---

# Phase 3 — Acceptance (back to management layer)

Goal: judge the built code against the spec, with **CEO + QA eyes**. This closes the loop
and decides whether the cycle is done or iterates.

Inputs: `spec.md`, `handoff.md`, `tasks.md` (under `openspec/changes/<slug>/`), and the implementation.
Output: `openspec/changes/<slug>/acceptance.md`.

Confirm the `acceptance` artifact is `ready` (tasks `done`), then pull its template +
upstream artifact content + rules before writing:

```bash
openspec status --change <slug> --schema keel-gsd --json
openspec instructions acceptance --change <slug> --schema keel-gsd --json
# write -> openspec/changes/<slug>/acceptance.md
```

(CLI missing? Copy `templates/acceptance.md` into the fallback cycle dir instead.)

## Review checklist

1. **Does the implementation match the spec?** Walk each core feature and each acceptance
   criterion from `handoff.md`. Mark pass / fail with evidence (test output, a run, a screenshot).
2. **Was anything built beyond the spec?** Scope creep is common — engineers like to "add a
   little extra". **Flag every out-of-spec addition** explicitly. Adding unrequested behavior
   is a defect against this process, even if the code is good.
3. **Does the core flow work?** Run it end-to-end.
4. **Are edge cases handled?** Check the ones brainstorming identified.
5. **(If UI) does it meet the design judgment criteria** set in Phase 1?

## Evidence rule

Acceptance claims need evidence. "Tests pass" means you ran them and saw green. Prefer
delegating the QA pass to a **separate** verifier subagent so the builder does not grade
its own homework.

## Outcome

Record in `acceptance.md`:

- **Accepted** — spec met, no unflagged scope creep, core flow + edge cases pass. Cycle done.
- **Iterate** — list the gaps. These feed back into **Phase 1** (refine the spec) or
  **Phase 2** (fix the build). Repeat the loop until the spec is met.

## Cycle close — teardown

Only applies if the cycle was opened in **worktree mode** (Phase 1, Step 0a). In the
default in-place flow there is nothing extra to tear down.

- **Accepted:** finish the worktree — merge or hand the `keel/<slug>` branch back to the
  operator, delegating the git mechanics to `Skill(skill: "using-git-worktrees")` — and
  clear the cycle's `.keel/active` marker.
- **Iterate / aborted:** leave the worktree and branch in place; the marker and worktree
  are the operator's to keep or remove while the cycle is still in flight.

Do not re-implement git here — `using-git-worktrees` owns worktree/branch removal.
