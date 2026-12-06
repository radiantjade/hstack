# Contract Deliver protocol

This file gives the message and record templates for `contract-deliver`.
Keep every message concise and structured so neither session drifts outside the `Contract`.

## Contract format

Present one scannable 4-section `Contract` in Step 1 (about 15 to 20 lines total, short plain active sentences, no dense prose or symbol soup):

```markdown
# Contract: <short title>

## 1. Goal (What changes)
<2 to 3 short plain sentences that any reader can understand at once.>

## 2. In-Contract (guaranteed deterministically)
- C1. <1 to 2 short sentences of observable behavior or metric>. (Check: <command / test / environment>)
- C2. <1 to 2 short sentences of observable behavior or metric>. (Check: <command / test / environment>)

## 3. Out-of-Contract (probabilistic — unverified in this delivery)
- <adjacent path or caller found in code, e.g. ublk path>
- <failure mode or scope excluded for now>
- Baseline defects not introduced by this change

## 4. Base and Models
- Base: `<repo>` `<branch>` at `<short-sha>`
- Audit: <provider / model / effort>
- Deliver: <provider / model / effort>
```

### Visual sheet (when the host supports inline HTML, such as T3 Code `html_render`)

Render the same four sections as one minimal monochrome technical sheet instead of plain text:

- Layout: transparent background, thin hairline horizontal dividers (`1px solid var(--border)`), zero outer or nested cards, zero rounded pills, and zero bright highlight badges on `C1..Cn`.
- Palette: use only `var(--foreground)`, `var(--muted-foreground)`, and `var(--border)` so dark and light themes both keep full text contrast. Never put small text in `--destructive` or `--accent-foreground`.
- Section 1: 2 to 3 short plain sentences plus one clean sharp-cornered (`rx="0"`) inline SVG architecture or flow diagram (solid vs. dashed lines, monochrome).
- Section 2: borderless hairline table with plain monospace `C1..Cn` labels on the left and short behavior plus check lines on the right.
- Sections 3 and 4: two-column layout with a plain list for `Out-of-Contract` and a compact key-value table for Base and Models.
- Preview in both `dark` and `light` modes with `html_preview` before calling `html_render`. Pass the plain Markdown version verbatim inside `Audit brief` and `Deliver brief`.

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
