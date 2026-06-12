'use strict';
//
// Behavioural tests for scripts/hooks/keel-spec-gate.js — the keel Iron-Rule
// PreToolUse gate. Dependency-free: node:test + node:assert only.
//
// The hook reads a PreToolUse payload as JSON on stdin and signals its verdict
// via exit code: 0 = allow, 2 = block. It only acts while `<cwd>/.keel/active`
// exists; otherwise it is a no-op. We drive it as a child process against a
// throwaway temp cwd so the tests never touch the real repo state.

const { test } = require('node:test');
const assert = require('node:assert');
const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const HOOK = path.join(__dirname, '..', 'scripts', 'hooks', 'keel-spec-gate.js');

// Run the hook against a fresh temp cwd. `arm` controls whether the
// `.keel/active` marker exists. Returns the child process exit code.
function runGate({ tool = 'Edit', filePath, arm = true, env = {} } = {}) {
  const cwd = fs.mkdtempSync(path.join(os.tmpdir(), 'keel-gate-'));
  try {
    if (arm) {
      fs.mkdirSync(path.join(cwd, '.keel'), { recursive: true });
      fs.writeFileSync(path.join(cwd, '.keel', 'active'), 'test-cycle');
    }
    const payload = JSON.stringify({
      tool_name: tool,
      cwd,
      tool_input: { file_path: filePath },
    });
    const res = spawnSync(process.execPath, [HOOK], {
      input: payload,
      env: { ...process.env, ...env },
      encoding: 'utf8',
    });
    return res.status;
  } finally {
    fs.rmSync(cwd, { recursive: true, force: true });
  }
}

test('no marker → allow (no-op outside a keel cycle)', () => {
  assert.strictEqual(runGate({ arm: false, filePath: 'src/index.js' }), 0);
});

test('marker + product code → block (exit 2)', () => {
  assert.strictEqual(runGate({ filePath: 'src/index.js' }), 2);
});

test('marker + markdown → allow', () => {
  assert.strictEqual(runGate({ filePath: 'docs/notes.md' }), 0);
});

test('marker + openspec artifact → allow', () => {
  assert.strictEqual(runGate({ filePath: 'openspec/changes/foo/spec.md' }), 0);
});

test('marker + templates/ path → allow', () => {
  assert.strictEqual(runGate({ filePath: 'templates/spec.md' }), 0);
});

test('KEEL_GATE=off → allow even for product code', () => {
  assert.strictEqual(
    runGate({ filePath: 'src/index.js', env: { KEEL_GATE: 'off' } }),
    0,
  );
});

test('non-edit tool (Read) → allow', () => {
  assert.strictEqual(runGate({ tool: 'Read', filePath: 'src/index.js' }), 0);
});
