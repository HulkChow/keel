# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Documented OpenSpec as the primary state model across all standalone docs
  (`README.md`, `README.zh-CN.md`, `ARCHITECTURE.md`, `docs/workflow.md`,
  `.cursor/rules/keel-workflow.mdc`): cycle artifacts live under
  `openspec/changes/<slug>/`, with `docs/keel/<YYYY-MM-DD>-<slug>/` as the
  explicit no-`openspec` fallback. Previously docs still described the old
  copy-`templates/` model as primary, diverging from the phase skills.
- Marked `templates/*.md` headers as the no-OpenSpec fallback copies (the
  primary path pulls templates via `openspec instructions <artifact>`).
- `package.json`: gave the `gstack` dependency a `git` URL
  (`garrytan/gstack`) and demoted `localPath` to an optional `GSTACK_DIR`
  override, matching the other dependency entries.

### Added

- Optional **git-worktree-per-cycle isolation** (opt-in). `phase-define` Step 0a now
  detects a git repo and asks whether to run the cycle inside a dedicated worktree on a
  slug-derived branch (`keel/<slug>`); the worktree, `.keel/active` marker, and artifacts
  are created together and torn down at cycle close in `phase-accept`. Git mechanics are
  delegated to superpowers' `using-git-worktrees`. The default is unchanged: opt-out,
  non-git, or no-superpowers runs in-place exactly as before, with no new hard dependency.
- Behavioural test for `scripts/hooks/keel-spec-gate.js`
  (`test/keel-spec-gate.test.js`, dependency-free `node:test`).
- CI now validates the `keel-gsd` schema YAML and runs the spec-gate test.

## [0.1.0]

### Added

- Initial release of the **keel** GSD middle-layer orchestrator.
- `skills/keel/` orchestrator plus the phase skills `phase-define`, `phase-build`,
  `phase-accept`, and `gsd-handoff`.
- Artifact templates: `spec.md`, `handoff.md`, `tasks.md`, `acceptance.md`.
- `schemas/keel-gsd/` OpenSpec schema and templates driving the artifact DAG.
- Karpathy behavioral guidelines vendored as `skills/karpathy-guidelines/` and
  `.cursor/rules/karpathy-guidelines.mdc` (MIT, see `NOTICE`).
- Per-harness adapters: `.claude-plugin/`, `.codex-plugin/`, `.cursor/`.
- `scripts/install.sh` to wire keel into Claude Code / Codex / Cursor.
- `scripts/hooks/keel-spec-gate.js` PreToolUse hook enforcing the Iron Rule.
