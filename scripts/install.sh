#!/usr/bin/env bash
#
# keel installer — installs ONLY the keel GSD middle layer.
#
# Prerequisites (the user MUST install these themselves before keel is usable):
#   - gstack (management layer):   https://github.com/garrytan/gstack
#   - superpowers (execution layer): https://github.com/obra/superpowers
#
# karpathy cross-cutting rules are vendored in-repo, so they need no install.
#
# This script:
#   1. Places the keel skills + templates into the chosen harness.
#   2. Checks for the prerequisites and prints install hints when missing.
#      It does NOT fetch, clone, or run setup for them.
#
# Usage:
#   ./scripts/install.sh [--harness claude|codex|cursor] [--dry-run]

set -euo pipefail

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"

GSTACK_REPO_URL="https://github.com/garrytan/gstack"
SUPERPOWERS_REPO_URL="https://github.com/obra/superpowers"
OPENSPEC_PKG="@fission-ai/openspec"

HARNESS=""
DRY_RUN=0

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log()  { printf '  %s\n' "$*"; }
ok()   { printf '  \033[32mok\033[0m  %s\n' "$*"; }
warn() { printf '  \033[33mwarn\033[0m %s\n' "$*"; }
err()  { printf '  \033[31merr\033[0m  %s\n' "$*" >&2; }
hr()   { printf '%s\n' "------------------------------------------------------------"; }

run() {
  # Echo the command; execute unless --dry-run.
  log "\$ $*"
  if [ "$DRY_RUN" -eq 0 ]; then
    "$@"
  fi
}

usage() {
  sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

# ---------------------------------------------------------------------------
# Arg parsing
# ---------------------------------------------------------------------------
while [ $# -gt 0 ]; do
  case "$1" in
    --harness) HARNESS="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage 0 ;;
    *) err "unknown argument: $1"; usage 1 ;;
  esac
done

# ---------------------------------------------------------------------------
# Harness selection
# ---------------------------------------------------------------------------
if [ -z "$HARNESS" ]; then
  if [ -d "$CLAUDE_HOME" ]; then
    HARNESS="claude"
  elif [ -d "$CODEX_HOME" ]; then
    HARNESS="codex"
  elif [ -d "$REPO_DIR/.cursor" ]; then
    HARNESS="cursor"
  else
    HARNESS="claude"
  fi
  log "auto-detected harness: $HARNESS (override with --harness)"
fi

case "$HARNESS" in
  claude|codex|cursor) ;;
  *) err "unsupported harness: $HARNESS (expected claude|codex|cursor)"; exit 1 ;;
esac

# ---------------------------------------------------------------------------
# Banner
# ---------------------------------------------------------------------------
hr
log "keel installer"
log "repo:    $REPO_DIR"
log "harness: $HARNESS"
[ "$DRY_RUN" -eq 1 ] && warn "DRY RUN — no changes will be written"
hr

# ---------------------------------------------------------------------------
# 1. Place keel skills
# ---------------------------------------------------------------------------
log "[1/3] installing keel GSD skills"

install_skills_claude() {
  local dest="$CLAUDE_HOME/skills"
  run mkdir -p "$dest"
  run cp -R "$REPO_DIR/skills/." "$dest/"
  # Place templates inside the keel skill directory for reference
  run mkdir -p "$dest/keel/templates"
  run cp -R "$REPO_DIR/templates/." "$dest/keel/templates/"
  # Place the spec-gate hook alongside the keel skill (registered in settings.json)
  run mkdir -p "$dest/keel/hooks"
  run cp -R "$REPO_DIR/scripts/hooks/." "$dest/keel/hooks/"
  ok "skills -> $dest"
}

case "$HARNESS" in
  claude)
    install_skills_claude
    ;;
  codex)
    dest="$CODEX_HOME/skills"
    run mkdir -p "$dest"
    run cp -R "$REPO_DIR/skills/." "$dest/"
    run mkdir -p "$dest/keel/templates"
    run cp -R "$REPO_DIR/templates/." "$dest/keel/templates/"
    run mkdir -p "$dest/keel/hooks"
    run cp -R "$REPO_DIR/scripts/hooks/." "$dest/keel/hooks/"
    ok "skills -> $dest"
    ;;
  cursor)
    log "Cursor uses .cursor/rules/*.mdc already present in this repo; no copy needed."
    ok "rule: $REPO_DIR/.cursor/rules/keel-workflow.mdc"
    ;;
esac

# ---------------------------------------------------------------------------
# 2. Deploy the keel-gsd OpenSpec schema (user-global)
# ---------------------------------------------------------------------------
hr
log "[2/3] installing keel-gsd OpenSpec schema"

SCHEMA_SRC="$REPO_DIR/schemas/keel-gsd"
SCHEMA_DEST="${XDG_DATA_HOME:-$HOME/.local/share}/openspec/schemas/keel-gsd"

if [ -d "$SCHEMA_SRC" ]; then
  run mkdir -p "$SCHEMA_DEST"
  run cp -R "$SCHEMA_SRC/." "$SCHEMA_DEST/"
  ok "schema -> $SCHEMA_DEST"
  # Validate when the openspec CLI is present (best-effort; never fatal).
  if [ "$DRY_RUN" -eq 0 ] && command -v openspec >/dev/null 2>&1; then
    if openspec schema validate keel-gsd >/dev/null 2>&1; then
      ok "schema 'keel-gsd' validated"
    else
      warn "schema 'keel-gsd' failed validation — run: openspec schema validate keel-gsd"
    fi
  fi
else
  warn "schema source not found: $SCHEMA_SRC (skipping)"
fi

# ---------------------------------------------------------------------------
# 3. Prerequisite check (NO install — user installs these themselves)
# ---------------------------------------------------------------------------
hr
log "[3/3] checking prerequisites"

# openspec CLI: keel's state model is driven by `openspec status/instructions`.
if command -v openspec >/dev/null 2>&1; then
  ok "openspec CLI detected ($(openspec --version 2>/dev/null || echo '?'))"
else
  warn "openspec CLI NOT detected — install it first: npm i -g $OPENSPEC_PKG"
  warn "  keel phase skills query 'openspec status/instructions' for state."
fi

# gstack: a global setup creates ~/.gstack
if [ -d "$HOME/.gstack" ]; then
  ok "gstack detected (~/.gstack present)"
else
  warn "gstack NOT detected — install it first: $GSTACK_REPO_URL"
  warn "  Phase 1/3 management skills will fall back to inline guidance until then."
fi

# superpowers: detected via the harness plugin list when available
case "$HARNESS" in
  claude)
    if command -v claude >/dev/null 2>&1 \
        && claude plugin list 2>/dev/null | grep -qi 'superpowers'; then
      ok "superpowers plugin detected"
    else
      warn "superpowers NOT detected — install it first: $SUPERPOWERS_REPO_URL"
      warn "  Phase 2 build skills will fall back to inline guidance until then."
    fi
    ;;
  codex|cursor)
    log "superpowers prerequisite: $SUPERPOWERS_REPO_URL"
    log "  (no automatic detection on $HARNESS; ensure it is installed.)"
    ;;
esac

log "karpathy rules are vendored in-repo (skills/karpathy-guidelines + .cursor/rules) — no install needed."

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
hr
ok "keel installed for harness: $HARNESS"
log "Start a cycle by invoking the 'keel' skill (e.g. /keel in Claude Code)."

# Spec-gate registration hint (the hook is COPIED above but must be REGISTERED
# in settings.json by the user — keel does not edit settings.json automatically).
if [ "$HARNESS" = "claude" ]; then
  hr
  log "spec-gate hook installed at: $CLAUDE_HOME/skills/keel/hooks/keel-spec-gate.js"
  log "To enforce the Iron Rule, register it as a PreToolUse hook in"
  log "  $CLAUDE_HOME/settings.json  (merge into any existing hooks):"
  cat <<'HINT'

    "hooks": {
      "PreToolUse": [
        {
          "matcher": "Write|Edit|MultiEdit",
          "hooks": [
            { "type": "command",
              "command": "node \"$HOME/.claude/skills/keel/hooks/keel-spec-gate.js\"" }
          ]
        }
      ]
    }

HINT
  log "It fails open: a no-op unless a .keel/active marker exists in the cwd."
  log "Escape hatch: run with KEEL_GATE=off, or rm .keel/active."
fi

[ "$DRY_RUN" -eq 1 ] && warn "this was a DRY RUN — re-run without --dry-run to apply"
hr
