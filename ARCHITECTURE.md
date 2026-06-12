# Architecture

keel is the **middle layer** of a three-layer development stack. It does
not do the management thinking or the coding itself — it **translates** between them and
keeps a cycle honest.

## The three layers

```
┌─────────────────────────────────────────────────────────────┐
│  MANAGEMENT LAYER  (gstack)                                   │
│  CEO · PM · Architect · QA judgment                           │
│  skills: office-hours, plan-ceo-review, design-review, qa     │
│  Decides WHAT to build and WHETHER it's acceptable.           │
└───────────────▲──────────────────────────────┬───────────────┘
                │ approved spec                 │ acceptance verdict
                │                               ▼
┌───────────────┴──────────────────────────────────────────────┐
│  MIDDLE LAYER  (GSD — THIS REPO)                              │
│  requirement → spec → context translation → task breakdown    │
│  → alignment feedback                                         │
│  Outputs: clear tasks, complete context, acceptance criteria. │
│  skills: keel (orchestrator), phase-define, gsd-handoff,   │
│          phase-build, phase-accept                            │
└───────────────┬──────────────────────────────▲───────────────┘
                │ handoff (context+criteria)    │ verified code
                ▼                               │
┌──────────────────────────────────────────────┴───────────────┐
│  EXECUTION LAYER  (superpowers)                               │
│  TDD cycle · code quality · debug & delivery                  │
│  skills: brainstorming, test-driven-development,              │
│          verification-before-completion, systematic-debugging │
│  Decides HOW to build it, and proves it works.                │
└───────────────────────────────────────────────────────────────┘

CROSS-CUTTING (andrej-karpathy-skills): Think Before Coding · Simplicity First ·
Surgical Changes · Goal-Driven Execution — applied in every layer.
```

## Why a middle layer

Management speaks in *value and judgment*; execution speaks in *code and tests*. Left to
itself, an agent collapses the two and starts coding before the problem is understood. The
GSD layer enforces a contract between them:

1. **Down-translation (spec → build):** the `gsd-handoff` skill turns an approved spec into
   a build contract — complete context, hard constraints, and **acceptance criteria that
   each trace back to a spec line**. The builder never re-derives intent.
2. **Up-translation (build → judgment):** `phase-accept` checks the implementation against
   exactly those criteria and flags anything built beyond the spec.

## The artifact chain

Each cycle produces four artifacts, managed by OpenSpec under
`openspec/changes/<slug>/` (or, with no `openspec` CLI, under the fallback
`docs/keel/<YYYY-MM-DD>-<slug>/`):

| Artifact        | Phase        | Skill          | Role                                  |
| --------------- | ------------ | -------------- | ------------------------------------- |
| `spec.md`       | 1 Define     | phase-define   | The contract: problem, features, criteria |
| `handoff.md`    | bridge       | gsd-handoff    | Context + constraints + acceptance criteria |
| `tasks.md`      | 2 Build      | phase-build    | Ordered, verifiable build tasks       |
| `acceptance.md` | 3 Accept     | phase-accept   | Pass/fail vs spec; scope-creep flags  |

The chain is the source of truth. Phase N reads phase N-1's artifact; nothing is implied.

## Dependency model

This repo declares its dependencies in `package.json` (`keel.dependsOn[]`), but it
does **not** install them. The two adjacent layers are **prerequisites the user
installs themselves** before running keel:

- Management layer — [garrytan/gstack](https://github.com/garrytan/gstack)
- Execution layer  — [obra/superpowers](https://github.com/obra/superpowers)

The cross-cutting rules `andrej-karpathy-skills` are **vendored directly into this
repo** (MIT): `skills/karpathy-guidelines/SKILL.md` for Claude/Codex and
`.cursor/rules/karpathy-guidelines.mdc` for Cursor — small, stable, and bundled so
the workflow carries no extra plugin dependency for them (see `NOTICE` for
attribution).

`scripts/install.sh` places the keel skills into the chosen harness, deploys the
`keel-gsd` OpenSpec schema (user-global), and then checks for the prerequisites
(openspec CLI, gstack, superpowers), printing install hints when they're missing. It
never fetches or runs setup for them. Per-harness adapters live in
`.claude-plugin/`, `.codex-plugin/`, and `.cursor/rules/`.

## Degraded mode

Any dependency may be absent. The orchestrator checks availability and, when a layer is
missing, falls back to the inline guidance embedded in each phase skill rather than skipping
the phase's intent. This keeps the workflow runnable even with only this repo present.
