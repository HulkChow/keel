#!/usr/bin/env node
//
// keel spec-gate — PreToolUse hook (Write/Edit/MultiEdit)
//
// Enforces the keel Iron Rule: do not write PRODUCT CODE until an approved
// spec exists. State-gated, not global — it only acts while a keel cycle is
// mid-Phase-1, signalled by the marker file `<cwd>/.keel/active`.
//
//   phase-define writes  .keel/active  when Phase 1 starts.
//   phase-define removes .keel/active  once the user approves spec.md.
//
// So in normal (non-keel) work the marker is absent and this hook is a no-op.
//
// Behaviour:
//   - No marker        -> allow (exit 0).
//   - Marker present:
//       - target is .md / docs/ / templates/ / .keel/ / .claude/  -> allow.
//       - anything else (product code) -> block (exit 2, reason on stderr).
//   - KEEL_GATE=off env -> always allow (escape hatch).
//
// Fails OPEN: any parse/IO error exits 0 so the hook can never wedge editing.

'use strict';
const fs = require('fs');
const path = require('path');

function allow() { process.exit(0); }

function main() {
  if (process.env.KEEL_GATE === 'off') return allow();

  let raw = '';
  try { raw = fs.readFileSync(0, 'utf8'); } catch (_) { return allow(); }

  let data;
  try { data = JSON.parse(raw || '{}'); } catch (_) { return allow(); }

  const tool = data.tool_name || '';
  if (tool !== 'Write' && tool !== 'Edit' && tool !== 'MultiEdit') return allow();

  const cwd = data.cwd || process.cwd();
  const marker = path.join(cwd, '.keel', 'active');
  if (!fs.existsSync(marker)) return allow(); // not in an unapproved keel cycle

  const input = data.tool_input || {};
  const filePath = input.file_path || input.filePath || '';
  if (!filePath) return allow();

  // Path relative to the working repo, normalised to forward slashes.
  let rel = path.relative(cwd, path.resolve(cwd, filePath));
  rel = rel.split(path.sep).join('/');

  // Allow specs, docs, templates, keel state, openspec change/state dirs,
  // and harness config — these are exactly what Phase 1 needs to write.
  // (openspec/ holds the cycle's artifacts under openspec/changes/<slug>/.)
  const allowedPrefixes = ['docs/', 'templates/', '.keel/', '.claude/', 'openspec/'];
  const isMarkdown = filePath.endsWith('.md');
  const inAllowedDir = allowedPrefixes.some((p) => rel.startsWith(p)) ||
    rel.includes('/.claude/');
  if (isMarkdown || inAllowedDir) return allow();

  // Block product-code edits.
  let cycle = '(unknown cycle)';
  try { cycle = fs.readFileSync(marker, 'utf8').trim() || cycle; } catch (_) {}

  process.stderr.write(
    '[keel spec-gate] Blocked editing product code: ' + rel + '\n\n' +
    'A keel cycle is active (' + cycle + ') but its spec.md is NOT yet approved.\n' +
    'Iron Rule: do not write product code until an approved spec exists.\n\n' +
    'Finish Phase 1 first — invoke Skill(skill: "phase-define") and get the\n' +
    'user\'s sign-off. On approval, phase-define removes .keel/active and this\n' +
    'gate opens automatically.\n\n' +
    'Escape hatch (not actually in a keel cycle?): rm ' +
    path.join(cwd, '.keel', 'active') + '   — or run with KEEL_GATE=off\n'
  );
  process.exit(2);
}

main();
