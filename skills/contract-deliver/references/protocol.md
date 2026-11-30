# Contract Deliver protocol

Message and record templates for `contract-deliver`. Keep every handoff concise
and structured so neither session drifts outside the `Contract`.

## Contract format

Present this 1-page Contract to the user in Step 1. Keep it scannable in under
30 seconds.

```markdown
# Contract: <short title>

Base: `<branch>` at `<short-sha>` (target repo: `<path>`)

## In-Contract (guaranteed deterministically)
- **C1.** <observable behavior / metric> — verify via <command / test / scenario>
- **C2.** <observable behavior / metric> — verify via <command / test / scenario>

## Out-of-Contract (probabilistic — unobserved in this delivery)
- <adjacent path or caller discovered in code, e.g. ublk path>
- <failure mode / edge intentionally excluded for now>
- Pre-existing baseline defects not introduced by this change
```

## Deliver brief

Send this brief when launching the persistent `Deliver` session:

```markdown
Role: Deliver (skill: contract-deliver)
Contract session: <Contract session/thread ID>
Worktree: <worktree path> on branch <branch> (from <base ref> @ <base sha>)

<locked 1-page Contract verbatim>

Instructions:
1. Plan execution briefly before editing (default single session; use parallel workers only for disjoint, self-contained slices that do not depend on another active worker's internals).
2. Implement the change and prepare checks for C1..Cn only.
3. Before running slow/costly checks, send the 1:1 Check Mapping to the Contract session and wait for FREEZE.
4. Observe only In-Contract checks (plus compile/type checks needed to run them). Do not chase Out-of-Contract items.
5. If any C1..Cn proves structurally impossible, stop immediately and send concrete evidence to the Contract session.
```

## Worker brief

Use this brief only when `Deliver` spawns a parallel worker session in Step 2:

```markdown
Role: Deliver worker (owned by Deliver session)
Worktree / branch: <worktree path> (<branch>)
Owned paths (edit only these): <explicit file/directory list>

## Context & landed boundary
- Contract items served: <C-ids>
- Existing code / landed interfaces to build against: <paths or summary>
  (Read any existing repo code you need; do not rely on other concurrent workers' unfinished edits.)

## Task & done condition
- <concrete deliverable for this slice>
- Local check to pass before reporting back: <focused build/test command>
- Do not edit files outside your owned paths, do not make final commits, and report back to Deliver only.
```

## Check Mapping

`Deliver` sends this table in Step 2 (no narrative essays):

```markdown
# Check Mapping — <short title>

Commit / working state: `<sha or dirty summary>`

| ID | Check location / command | Setup & pass predicate |
|---|---|---|
| C1 | `<file:lines>` / `<cmd>` | <exact condition & deterministic pass rule> |
| C2 | `<file:lines>` / `<cmd>` | <exact condition & deterministic pass rule> |
```

## Audit verdict

`Contract` replies with either **`FREEZE`** or **`REVISE`**:

### `FREEZE` (or `RE-FREEZE`)

```markdown
Verdict: FREEZE

Frozen checks:
- `<path>` (`<git blob or sha256>`)
- `<path>` (`<git blob or sha256>`)

Narrow-Literal notes (filed as Out-of-Contract at Step 5, if any):
- <optional 1-line note>

Proceed to Step 4 (Deterministic Run). Do not modify frozen check files without a RE-FREEZE request.
```

### `REVISE`

First pass locks `#1..#N`. Later passes report only the status of `#1..#N` and
never append new numbers.

```markdown
Verdict: REVISE

- **#1 [C2 — Invalid]:** <exact flaw in the check>. **Pass condition:** <exact edit that satisfies #1>.
- **#2 [C3 — Over-scope]:** <Out-of-Contract check included>. **Pass condition:** <remove it>.
```

## Commit / PR summary

`Deliver` appends a short block to the final commit message or PR body so `ship`
and humans can read what was guaranteed straight from Git history:

```text
Contract:
- Guaranteed: C1 (<result>), C2 (<result>)
- Verified by: <commands / test names>
- Unverified (see issues): <issue keys/links, or "none">
```

*(If a public open-source repository forbids internal links/notes in commit
messages, put the block in the PR body or private tracker instead.)*

## Filing Out-of-Contract Issues

At Step 5, `Contract` files one concise Issue per concrete, actionable
`Out-of-Contract` gap (use the host's issue tools such as `create_issue`, `gh
issue create`, or the project's tracker; if the repository has no issue tracker
at all, append to the local file the user designates).

Each Issue carries:
- **Title:** clear product gap (e.g., `Verify ublk compatibility after blk-xfer-fast`)
- **Label:** `unverified` (or the repo's matching label)
- **Body (4 lines):**
  - **Source:** `<branch>` / `<commit>` (`<short title>`)
  - **Gap:** exact unverified path or failure mode
  - **Affected paths:** `<files / modules>` (so `ship` can quickly test if obsolete)
  - **Suggested exposure gate:** e.g., `staging` / `beta` / `release`
