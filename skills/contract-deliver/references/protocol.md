# Contract Deliver protocol

This file gives the message and record templates for `contract-deliver`.
Keep every message concise and structured so neither session drifts outside the `Contract`.

## Contract format

Present two parts to the user in Step 1, then open an approval question card (`ask_question`) with `fire` first:

1. **Plain summary (4 to 5 short lines, user's language, no jargon):**
   - What changes for the user or system
   - What tests or real runs prove completion
   - What stays out of scope for now
   - Agreed `Audit` and `Deliver` models

2. **Full 1-page `Contract`** (passed verbatim to `Audit` and `Deliver`):

```markdown
# Contract: <short title>

Base: `<branch>` at `<short-sha>` (target repo: `<path>`)

## In-Contract (guaranteed deterministically)
- **C1.** <observable behavior / metric> — verify via <command / test / scenario>
- **C2.** <observable behavior / metric> — verify via <command / test / scenario>

## Out-of-Contract (probabilistic — unverified in this delivery)
- <adjacent path or caller found in code, e.g. ublk path>
- <failure mode / edge excluded for now>
- Baseline defects not introduced by this change
```

Approval question card (`ask_question`):
- `(Recommended) fire — lock Contract and start Audit`
- `Revise Contract scope`

## Audit brief

Send this brief from the active session right after `fire` when you start the persistent `Audit` session:

```markdown
Role: Audit (skill: contract-deliver)
Origin session: <origin discussion session/thread ID>
Deliver model: <provider / model / options agreed with the user>
Base: <branch> at <base sha> (target repo: <path>)

<locked 1-page Contract verbatim>

Decision context (why boundaries were drawn):
- <short bullet 1 from the discussion>
- <short bullet 2 from the discussion>

Instructions:
1. Start one persistent Deliver session in a dedicated Git worktree on a new branch from the approved base, using the agreed Deliver model and the Deliver brief.
2. Do not edit product code and do not manage how Deliver implements changes.
3. Audit Deliver's 1:1 Check Mapping in Step 3 (Checklist Lock + Narrow-Literal) and reply with FREEZE or REVISE.
4. After Deliver finishes Step 4, run the Step 5 mechanical checks, file concrete Out-of-Contract Issues, and send the Final Delivery Report back to Origin session.
5. Escalate to Origin session only if Deliver proves an In-Contract item structurally Impossible.
```

## Deliver brief

`Audit` sends this brief when starting the persistent `Deliver` session in Step 2:

```markdown
Role: Deliver (skill: contract-deliver)
Audit session: <Audit session/thread ID>
Worktree: <worktree path> on branch <branch> (from <base ref> @ <base sha>)

<locked 1-page Contract verbatim>

Decision context:
- <short bullets carried from Audit brief>

Instructions:
1. Plan execution briefly before you edit code. You can work in one session or start parallel workers when parallel work helps (consider disjoint file ownership, substantial units, and independence from other active workers).
2. Implement the change and prepare checks for C1..Cn only.
3. Before you run slow or costly checks, send the 1:1 Check Mapping to Audit and wait for FREEZE.
4. Run only In-Contract checks (and compile or type checks needed to run them). Do not chase Out-of-Contract items.
5. If any C1..Cn item proves structurally impossible, stop at once and send concrete evidence to Audit.
```

## Worker brief

Use this brief when `Deliver` starts a parallel worker session in Step 2:

```markdown
Role: Deliver worker (owned by Deliver session)
Worktree / branch: <worktree path> (<branch>)
Owned paths (edit only these): <explicit file/directory list>

## Context and landed boundary
- Contract items served: <C-ids>
- Current code or landed interfaces to build against: <paths or summary>
  (Read any current repository code you need. Do not depend on another active worker's unfinished edits.)

## Task and done condition
- <concrete deliverable for this unit>
- Local check to pass before you report back: <focused build/test command>
- Do not edit files outside your owned paths.
- Do not make final commits.
- Report back to Deliver only.
```

## Check Mapping

`Deliver` sends this table to `Audit` in Step 2 without narrative text:

```markdown
# Check Mapping — <short title>

Commit / work tree state: `<sha or dirty summary>`

| ID | Check location / command | Setup and pass rule |
|---|---|---|
| C1 | `<file:lines>` / `<cmd>` | <exact condition and deterministic pass rule> |
| C2 | `<file:lines>` / `<cmd>` | <exact condition and deterministic pass rule> |
```

## Audit verdict

`Audit` replies to `Deliver` with either **`FREEZE`** or **`REVISE`**.

### `FREEZE` (or `RE-FREEZE`)

```markdown
Verdict: FREEZE

Frozen checks:
- `<path>` (`<git blob or sha256>`)
- `<path>` (`<git blob or sha256>`)

Narrow-Literal notes (for Step 5 Issues, if any):
- <optional 1-line note>

Proceed to Step 4 (Deterministic run). Do not edit frozen check files without a RE-FREEZE request.
```

### `REVISE`

Pass 1 locks `#1..#N`.
Later passes report only the status of `#1..#N` and never add new numbers.

```markdown
Verdict: REVISE

- **#1 [C2 — Invalid]:** <exact flaw in the check>. **Pass condition:** <exact edit that satisfies #1>.
- **#2 [C3 — Over-scope]:** <Out-of-Contract check included>. **Pass condition:** <remove it>.
```

## Commit and PR summary

`Deliver` adds a short block to the final commit message or PR body.
This block lets `ship` and humans read what the delivery proved from Git history:

```text
Contract:
- Guaranteed: C1 (<result>), C2 (<result>)
- Verified by: <commands / test names>
- Unverified (see issues): <issue keys/links, or "none">
```

If a public repository forbids internal notes in commit messages, put the block in the PR body or private tracker.

## File Out-of-Contract Issues

At Step 5, `Audit` files one concise Issue for each concrete, actionable `Out-of-Contract` gap.
Use the host issue tools (such as `create_issue` or `gh issue create`) or the project tracker.
If the repository has no issue tracker, add the items to the local file that the user chooses.

Each Issue must include these fields:

- **Title:** Clear product gap (such as `Verify ublk compatibility after blk-xfer-fast`).
- **Label:** `unverified` (or the repository equivalent).
- **Body (4 lines):**
  - **Source:** `<branch>` / `<commit>` (`<short title>`)
  - **Gap:** Exact unverified path or failure mode.
  - **Affected paths:** `<files / modules>` (so `ship` can check if obsolete).
  - **Suggested exposure gate:** Such as `staging`, `beta`, or `release`.

## Final Delivery Report

At Step 5, `Audit` sends this concise report back to the origin session (or directly to the user if no origin callback exists):

```markdown
# Delivery Accepted — <short title>

- Branch / commit: `<branch>` @ `<commit-sha>` (repo: `<path>`)
- Sessions: Audit <audit session link> | Deliver <deliver session link>
- In-Contract results:
  - C1: PASS (<key metric or command>)
  - C2: PASS (<key metric or command>)
- Frozen check diff: clean against FREEZE
- Out-of-Contract Issues filed: <issue links, or "none">
```
