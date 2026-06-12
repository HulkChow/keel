<!--
Template: acceptance.md  (Phase 3 — Acceptance output)
FALLBACK template — only used when the `openspec` CLI is absent. With openspec,
phase-accept pulls the template via `openspec instructions acceptance --schema keel-gsd`
and writes `openspec/changes/<slug>/acceptance.md`. Without it, copy this to
`docs/keel/<YYYY-MM-DD>-<slug>/acceptance.md` and fill in.
Produced by the phase-accept skill. Judge implementation vs spec; flag scope creep.
Claims need evidence. Prefer a separate verifier from the builder.
-->

# Acceptance — <feature name>

- **Date:** <YYYY-MM-DD>
- **Spec:** ./spec.md   **Handoff:** ./handoff.md   **Tasks:** ./tasks.md
- **Reviewer:** <name / agent — should NOT be the builder>
- **Verdict:** accepted | iterate

## Criteria review (vs handoff)

| # | Acceptance criterion | Pass? | Evidence (test output / run / screenshot) |
| - | -------------------- | ----- | ----------------------------------------- |
| 1 | <criterion>          | ✅/❌  | <evidence>                                |
| 2 | <criterion>          | ✅/❌  | <evidence>                                |

## Scope-creep check

> Anything built beyond the spec. Flag everything, even if it's good code.

- [ ] No out-of-spec additions found, OR:
- <addition> — <keep & spec it next cycle | revert>

## Core flow & edge cases

- **Core flow runs end-to-end:** ✅/❌ — <evidence>
- **Edge cases handled:** <case → result>

## Design criteria (if UI)

- **Meets Phase 1 judgment criteria:** good | passing | unacceptable — <notes>

## Outcome

- **Accepted** — spec met, no unflagged creep, core flow + edge cases pass. Cycle done.
- **Iterate** — gaps below feed back into Phase 1 (spec) or Phase 2 (build):
  - <gap → which phase>
