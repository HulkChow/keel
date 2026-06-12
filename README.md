# keel

An AI-friendly development workflow that pairs a **management layer** with an
**execution layer** through a thin **GSD middle layer**. It drives any feature through a
three-phase, cyclic process — **define → build → accept** — so the agent stops jumping
straight into the editor and instead builds the *right* thing, verifiably.

```
idea ──▶ Phase 1: DEFINE ──▶ [spec] ──▶ GSD handoff ──▶ Phase 2: BUILD ──▶ [code+tests]
            (gstack)                                       (superpowers)         │
            ▲                                                                    ▼
            └──────────────── Phase 3: ACCEPT ◀──────────────────────────── [acceptance]
                                  (gstack QA)        iterate until spec is met
```

## The three layers

| Layer          | Provided by                | Role                                                      |
| -------------- | -------------------------- | --------------------------------------------------------- |
| **Management** | `gstack`                   | CEO / PM / Architect / QA judgment — *what* and *why*     |
| **Middle (GSD)** | **this repo**            | Translate spec → tasks → acceptance; carry full context   |
| **Execution**  | `superpowers`              | TDD, verification-before-completion, systematic debugging |
| **Cross-cutting** | `andrej-karpathy-skills` | Think Before Coding · Simplicity · Surgical · Goal-Driven |

This repo **is** the middle layer. It depends on the other three; the management
and execution layers are **prerequisites you install yourself**.

## What's inside

- `skills/keel/` — the orchestrator. Invoke it (`/keel`) to run a full cycle.
- `skills/phase-define/`, `phase-build/`, `phase-accept/`, `gsd-handoff/` — the phase skills.
- `templates/` — `spec.md`, `handoff.md`, `tasks.md`, `acceptance.md` artifact templates.
- `scripts/install.sh` — wires everything into Claude Code / Codex / Cursor.
- `.claude-plugin/`, `.codex-plugin/`, `.cursor/` — per-harness adapters.

## Prerequisites

keel is the middle layer only. Before it can drive a full cycle, install the
management and execution layers yourself:

| Layer       | Repo                                                                 | Why it's required                            |
| ----------- | -------------------------------------------------------------------- | -------------------------------------------- |
| Management  | [garrytan/gstack](https://github.com/garrytan/gstack)                | Phase 1 (define) and Phase 3 (acceptance) skills |
| Execution   | [obra/superpowers](https://github.com/obra/superpowers)              | Phase 2 (build) skills — TDD, verification, debugging |
| State (CLI) | [openspec](https://www.npmjs.com/package/@fission-ai/openspec) (`npm i -g @fission-ai/openspec`) | Drives cycle state via the `keel-gsd` schema (artifacts under `openspec/changes/<slug>/`). Without it, keel falls back to `docs/keel/<date>-<slug>/`. |

Cross-cutting karpathy rules are vendored in this repo (MIT) — no install needed.

Without a prerequisite, the corresponding phase falls back to inline guidance,
so you can still run keel, but with reduced capability.

## Install

Clone this repo, then:

```bash
./scripts/install.sh --harness claude     # or: codex | cursor
./scripts/install.sh --dry-run            # preview without writing
```

The script does three things:

1. Copies the keel skills + templates into the chosen harness.
2. Deploys the `keel-gsd` OpenSpec schema (user-global) that drives cycle state.
3. Detects whether `openspec`, `gstack`, and `superpowers` are present and prints
   install hints when they aren't. **It never installs the prerequisites for you** —
   follow the links above.

## Use

In your project, invoke the orchestrator and let it walk the phases:

```
/keel          # Claude Code
```

It will: run office-hours + CEO/design review to produce an **approved spec**, hand off to
the build phase (brainstorm → TDD → verify), then run acceptance against the spec — looping
until the spec is met.

## The Iron Rule

**No product code until a spec exists and the user has approved it.** See
`docs/workflow.md` for the full playbook and `ARCHITECTURE.md` for how the layers connect.

## License

MIT — see `LICENSE`.
