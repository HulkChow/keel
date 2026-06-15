---
name: phase-define
description: Phase 1 of the keel workflow — define direction. Use to turn a fuzzy idea into an approved product spec via office-hours (YC six questions), CEO review (cut to the vital 20%), and design review (judgment criteria). Produces spec.md.
allowed-tools: Read, Write, Edit, Bash, Grep, Glob, AskUserQuestion, Task
triggers:
  - phase define
  - define direction
  - write the spec
  - office hours
---

# Phase 1 — Define direction (management layer)

Goal: produce a **clear product spec** — a problem definition with prioritized core
features and design judgment criteria. **Not** a solution or implementation plan.

This phase belongs to the management layer (gstack). Walk the three steps in order.

## Step 0 — open the cycle (OpenSpec change + arm the spec-gate)

Open the cycle as an OpenSpec change, then arm the Iron-Rule marker. Pick a `<slug>`.

```bash
openspec new change <slug> --schema keel-gsd --json   # creates openspec/changes/<slug>/
mkdir -p .keel
printf '%s\n' "openspec/changes/<slug>" > .keel/active
```

(If the `openspec` CLI is missing, fall back to a hand-made cycle dir
`docs/keel/<YYYY-MM-DD>-<slug>/` and put that path in `.keel/active` instead.)

While `.keel/active` exists, the PreToolUse spec-gate blocks edits to product code
(specs/docs/templates and `openspec/` stay allowed), so you cannot skip ahead to
building. The marker is removed at the Gate below once the user approves the spec.

### Step 0a — optional worktree isolation (opt-in, git repos only)

Concurrent cycles in one working tree collide: they share a single `.keel/active`
marker and land unreviewed code in the operator's main tree. A dedicated git worktree
per cycle fixes this. It is **opt-in** and only offered inside a git repo:

```bash
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo "git repo" || echo "not git"
```

- **Inside a git repo:** ASK the operator (e.g. via `AskUserQuestion`) — *"isolate this
  cycle in a worktree?"*. If **yes** and superpowers is available, delegate the git
  mechanics to `Skill(skill: "using-git-worktrees")` to create a worktree on a
  slug-derived branch **`keel/<slug>`**, then run the **rest of the cycle inside that
  worktree** — the `.keel/active` marker, `spec.md`, handoff, tasks, build, and
  acceptance are all created there, so the spec-gate scopes to that tree.
- **Opt out, OR not a git repo, OR superpowers unavailable:** proceed exactly as above
  (in-place, no worktree, no branch). Do **not** prompt outside a git repo. The default
  flow is unchanged — an operator who does nothing new sees no difference.

Do not re-implement git here — `using-git-worktrees` owns worktree/branch creation.
Teardown happens at cycle close (see Phase 3, `phase-accept`).

## Step 1 — office-hours (problem definition)

Invoke `/office-hours` if gstack is installed; otherwise run the YC six questions inline:

1. **Who** is the user? (Be specific — a named persona, not "everyone".)
2. **What pain** are they feeling? How acute, how frequent?
3. **Why are existing solutions insufficient?** What do they do today and where does it break?
4. **What is your essential difference** — the one thing you do that they can't?
5. How will the user **find** this? (distribution)
6. What does **success** look like, measurably?

Output: a crisp *problem definition*. Resist proposing features here.

## Step 2 — CEO review (cut to the vital 20%)

Invoke `/plan-ceo-review` if available; otherwise pressure-test the draft:

- The feature you planned to spend the most time on may not matter. **Cut it.**
- Identify the 20% of scope that decides 80% of the product's value. Concentrate there.
- Everything else goes to a "later / maybe" list, explicitly out of this cycle's scope.

## Step 3 — design review (judgment criteria) — only if there is UI

Invoke `/design-review` if available; otherwise establish, in writing:

- What counts as **good** design here? What is **passing**? What is **unacceptable**?
- These criteria become the rubric Phase 3 (acceptance) will judge against.

## Artifact

Pull the artifact template + project context + per-artifact rules from OpenSpec, then
write the spec into the change dir:

```bash
openspec instructions spec --change <slug> --schema keel-gsd --json
# write -> openspec/changes/<slug>/spec.md
```

Fill in: problem & users, core feature list with **priority ranking**, explicit
out-of-scope list, and design judgment criteria (if UI). (CLI missing? Copy
`templates/spec.md` into the fallback cycle dir instead.)

## Gate

**Present `spec.md` to the user and get explicit approval before leaving Phase 1.**
The spec is the contract for everything downstream. Do not proceed to handoff or build
until the user signs off.

Only **after** the user approves, close the cycle — this opens the spec-gate so Phase 2
can edit product code:

```bash
rm -f .keel/active
```

If the user requests changes instead of approving, leave the marker in place and iterate
on the spec.

(If this cycle was opened in worktree mode at Step 0a, the worktree and its `keel/<slug>`
branch are **not** removed here — they are torn down at cycle close in Phase 3,
`phase-accept`.)
