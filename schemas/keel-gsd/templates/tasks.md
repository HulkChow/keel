<!--
Template: tasks.md  (Phase 2 — Build code output)
keel-gsd OpenSpec artifact `tasks`; openspec writes it to openspec/changes/<slug>/tasks.md.
Produced by the phase-build skill. Ordered, independently verifiable build tasks.
A task is done ONLY when its verification passes. Never batch completions.
-->

# Tasks — <feature name>

- **Date:** <YYYY-MM-DD>
- **Handoff:** ./handoff.md

## Technical approach (brainstorming)

- **Data structures / interfaces:** <...>
- **Edge cases:** <...>
- **Test strategy:** <how each piece is proven>

## Task list (ordered)

> Each task carries its own verification. Tests not passing = not done. Behavior wrong = not done.

### T1 — <task>
- **Does:** <smallest slice that satisfies this>
- **Verification:** <command / test / observable check>
- **Status:** [ ] todo  [ ] in progress  [ ] verified-done
- **Evidence:** <test output / run result, filled when verified>

### T2 — <task>
- **Does:** <...>
- **Verification:** <...>
- **Status:** [ ] todo  [ ] in progress  [ ] verified-done
- **Evidence:** <...>

## Bugs found (systematic-debugging)

| Bug | Root cause (found first) | Fix | Verified |
| --- | ------------------------ | --- | -------- |
| <symptom> | <root cause> | <change> | [ ] |
