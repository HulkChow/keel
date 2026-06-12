# Workflow playbook

The formal three-phase, cyclic playbook keel runs. Invoke the orchestrator
(`/keel`) to walk it automatically, or follow it by hand.

> **The Iron Rule:** do not write product code until a spec exists and the user has
> approved it.

All artifacts for one cycle are managed by **OpenSpec** under
`openspec/changes/<slug>/`. Each phase pulls its template via
`openspec instructions <artifact> --schema keel-gsd`. If the `openspec` CLI is
not installed, keel falls back to copying `templates/*.md` into
`docs/keel/<YYYY-MM-DD>-<slug>/` by hand.

---

## Phase 1 — Define direction  (management layer · gstack)

Goal: an **approved spec** — a problem definition with prioritized features and design
criteria. Not a solution.

1. **office-hours** (`/office-hours`) — answer the YC six questions:
   who is the user · what pain · why existing solutions are insufficient · essential
   difference · how users find it · what measurable success looks like.
   → a crisp *problem definition*.
2. **CEO review** (`/plan-ceo-review`) — pressure-test. The feature you'd spend the most
   time on may not matter; **cut it**. Find the 20% that decides 80% of value; concentrate
   there. Everything else goes to an explicit out-of-scope list.
3. **design review** (`/design-review`) — *only if there is UI*. Write down what counts as
   good / passing / unacceptable. This becomes Phase 3's rubric.

**Artifact:** `spec` → `openspec/changes/<slug>/spec.md` (template via `openspec instructions spec`; fallback `templates/spec.md`).
**Gate:** the user explicitly approves the spec before anything downstream.

---

## GSD bridge — Handoff  (middle layer · this repo)

Translate the approved spec into a build contract (`/gsd-handoff`):

- **Goal** in one paragraph.
- **Complete context** — files, prior decisions, domain facts; link to real code.
- **Constraints** — what to preserve, what not to touch.
- **Acceptance criteria** — concrete and checkable; **each traces to a spec line**.

**Artifact:** `handoff` → `openspec/changes/<slug>/handoff.md` (template via `openspec instructions handoff`; fallback `templates/handoff.md`). Only in-scope items carry over.

---

## Phase 2 — Build code  (execution layer · superpowers)

Goal: **verified, test-covered code**. Read `handoff.md` first.

1. **brainstorming** (`/brainstorming`) — the "how": data structures, edge cases, test
   strategy. Break into ordered, independently verifiable tasks → `tasks.md`.
2. **coding + verification-before-completion** (`/verification-before-completion`) — for
   each task: implement the smallest slice, then verify.
   - Tests not passing = **not done**.
   - Behavior wrong = **not done**.
   - Mark done only after verifying. Never batch completions.
3. **systematic-debugging** (`/systematic-debugging`) — on any bug, find the **root cause
   first**, then fix, then verify no regression.

Dispatch independent tasks to subagents. Keep **authoring and verification in separate
passes** — the writer never signs off its own work.

**Artifact:** `tasks` → `openspec/changes/<slug>/tasks.md` (template via `openspec instructions tasks`; fallback `templates/tasks.md`) + the code.

---

## Phase 3 — Acceptance  (management layer · gstack QA)

Goal: judge implementation against the spec, with CEO + QA eyes.

1. **Match the spec?** Walk each acceptance criterion; mark pass/fail **with evidence**.
2. **Scope creep?** Flag everything built beyond the spec — even good code.
3. **Core flow** runs end-to-end?
4. **Edge cases** handled?
5. **(UI)** meets the Phase 1 design criteria?

Prefer a **separate verifier** from the builder.

**Artifact:** `acceptance` → `openspec/changes/<slug>/acceptance.md` (template via `openspec instructions acceptance`; fallback `templates/acceptance.md`).

---

## Iterate

Acceptance feeds back into Phase 1. If gaps remain, refine the spec (Phase 1) or fix the
build (Phase 2) and run the loop again. Repeat until the spec is met.

## Cross-cutting (every phase)

Apply the Karpathy guidelines throughout: **Think Before Coding · Simplicity First ·
Surgical Changes · Goal-Driven Execution**. They ship vendored in-repo, so always defer
to `/karpathy-guidelines`.

## Degraded mode

If a dependency layer is absent, each phase skill carries inline fallback guidance so the
phase's intent is preserved rather than skipped.
