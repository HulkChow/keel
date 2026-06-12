<!--
Template: spec.md  (Phase 1 — Define direction output)
FALLBACK template — only used when the `openspec` CLI is absent. With openspec,
phase-define pulls the spec template via `openspec instructions spec --schema keel-gsd`
and writes `openspec/changes/<slug>/spec.md`. Without it, copy this to
`docs/keel/<YYYY-MM-DD>-<slug>/spec.md` and fill in.
Produced by the phase-define skill. The spec is the contract for the whole cycle.
-->

# Spec — <feature name>

- **Date:** <YYYY-MM-DD>
- **Slug:** <kebab-case-slug>
- **Status:** draft | approved
- **Owner:** <name>

## Problem & users

- **Who is the user?** <specific persona, not "everyone">
- **What pain?** <how acute, how frequent>
- **Why are existing solutions insufficient?** <what they do today and where it breaks>
- **Essential difference:** <the one thing this does that alternatives can't>
- **How users find it:** <distribution>
- **Success looks like:** <measurable outcome>

## Core features (priority ranked)

> The vital 20% that decides product value. Keep this list short.

1. **P0 — <feature>** — <one line: what and why it matters>
2. **P1 — <feature>** — <...>
3. **P2 — <feature>** — <...>

## Out of scope (this cycle)

> Explicitly cut. Things tempting to build but not the vital 20%.

- <item> — <why deferred>

## Design judgment criteria (only if there is UI)

| Level         | Criteria                                  |
| ------------- | ----------------------------------------- |
| Good          | <what excellent looks like>               |
| Passing       | <minimum acceptable>                      |
| Unacceptable  | <what fails review outright>              |

## Approval

- [ ] User has reviewed and **approved** this spec. (Required before Phase 2.)
