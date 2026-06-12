<!--
Template: handoff.md  (GSD bridge output)
FALLBACK template — only used when the `openspec` CLI is absent. With openspec,
gsd-handoff pulls the template via `openspec instructions handoff --schema keel-gsd`
and writes `openspec/changes/<slug>/handoff.md`. Without it, copy this to
`docs/keel/<YYYY-MM-DD>-<slug>/handoff.md` and fill in.
Produced by the gsd-handoff skill. The single source of truth Phase 2 builds against.
Every acceptance criterion must trace back to a line in the approved spec.
-->

# Handoff — <feature name>

- **Date:** <YYYY-MM-DD>
- **Spec:** ./spec.md (must be approved)

## Goal (one paragraph)

<What this cycle ships, restated from the spec's prioritized core features.>

## Complete context

> Everything the builder needs so they don't re-derive intent. Link to real code.

- **Relevant files/modules:** <path:line — what it does, why it matters>
- **Prior decisions:** <decision — rationale>
- **Domain facts:** <fact the builder won't infer from code>

## Constraints (non-negotiable)

- **Tech / interfaces to preserve:** <...>
- **Do NOT touch:** <...>
- **Other:** <perf, security, compatibility>

## Acceptance criteria (checkable)

> Each must trace to a spec line. "What done looks like", not "how".

| # | Criterion                          | Traces to (spec) |
| - | ---------------------------------- | ---------------- |
| 1 | <observable, checkable condition>  | P0 — <feature>   |
| 2 | <...>                              | P1 — <feature>   |

## Out of scope (carried from spec)

- <item>
