---
name: ship
description: >-
  Clear a branch or commit for a target Exposure level (`staging`, `beta`,
  `release`, or `prod`). Triage open Out-of-Contract Issues and Contract
  history, close obsolete or covered items, run required checks, and start Fix
  sessions on failure. Use when the user invokes /ship or $ship, or when a
  session starts with a Ship or Fix brief. Discussion or edits of this skill do
  not start the workflow.
---

# Ship

Clear code for a target **Exposure** level without a full rescan from zero.
Each `contract-deliver` run leaves parts of the product unverified and files concrete gaps as Issues.
`ship` audits those open gaps against current code and the target Exposure.
It closes obsolete or covered items and runs only required checks.
It repairs failures in isolated **`Fix`** sessions and records a clean checkpoint.

Read [`references/model-routing.md`](references/model-routing.md) before you start a session.
Read [`references/protocol.md`](references/protocol.md) for triage, `Fix` brief, and report formats.

## Session roles

- **Active discussion session:** Confirm the `Ship` and `Fix` models per [`model-routing.md`](references/model-routing.md#confirm-at-start). Start one dedicated `Ship` session with the target ref and the Exposure level. Send the session link to the user so the active discussion stays clean. If you are in a new session opened only for this ship, confirm the two models. Then act directly as the `Ship` session.
- **`Ship` session:** Own Steps 1 through 5. Keep product code read-only. Start a **`Fix`** session whenever product code needs a repair.
- **`Fix` session:** Repair the failed checks in your assigned worktree. Prove that the failed checks and directly affected checks pass. Commit your changes and report back to `Ship`.

## Step 1: Set Exposure and collect history (`Ship` session)

1. Confirm two inputs and ask only if either input is missing:
   - **Target:** Branch or commit to clear (default: current `HEAD`).
   - **Exposure:** Target environment or audience (such as `staging`, `beta`, `release`, or `prod`).
2. Collect what changed and what stayed unverified:
   - List open Issues in the project issue tracker (especially `unverified` gaps and release blockers).
   - Examine commits since the previous `ship` checkpoint (`git log <last-ship-ref>..HEAD`) to read `Contract:` summaries and touched paths.
   - Identify required cumulative suites that the repository defines for this Exposure level.

**Done when:** `Ship` collected the target commit, the Exposure level, open Issues, recent commits, and required Exposure suites.

## Step 2: Triage into four buckets (`Ship` session)

Evaluate each open gap against current code at the target commit and the target Exposure.
Assign one bucket to each item:

| Bucket | Definition | Action |
|---|---|---|
| **`Obsolete`** | Later code deleted or replaced the affected path or layout | Close Issue with the replacing commit; zero verification |
| **`Covered`** | A later `Contract` or test already proved this path on current code | Close Issue with that proof; zero duplicate run |
| **`Defer`** | Gap stays valid, not required for this Exposure level | Keep Issue open for a higher Exposure level |
| **`Verify`** | Gap stays valid and required for this Exposure level | Add to the `Verify` set with exact check and pass rule |

Present the compact four-bucket triage table and the `Verify` list (with required Exposure suites) to the user ([protocol.md](references/protocol.md#triage-table)).
After the user approves (`fire`), execute Steps 3 through 5 without user input.

**Done when:** The user approved the triage table and the `Verify` set.

## Step 3: Run deterministic checks (`Ship` session)

1. Run every check in the approved `Verify` set on the exact target commit in its required environment (such as local, cloud lab, or `staging`).
2. Do not stop independent checks when one check fails. Collect the full batch of pass and fail results with raw evidence.
3. Flag any failure that already occurred identically on the baseline commit before the included changes. Report that baseline failure separately to the user instead of a silent hide or an endless repair loop.

**Done when:** Every check in the `Verify` set has raw `PASS` or `FAIL` evidence on the exact target commit.

## Step 4: Repair failures (`Ship` to `Fix` session, on failure only)

Skip Step 4 when Step 3 passes cleanly.

1. For each failure (or group of failures on shared files), start a **`Fix` session**. Use the `Fix` model slot in a dedicated worktree from the target commit.
2. Send the [Fix brief](references/protocol.md#fix-brief) with raw failure evidence and the exact check command that must pass.
3. `Fix` finds the root cause, repairs product code, and runs the failed checks and directly affected checks until they pass.
4. `Fix` commits the repair and returns the commit SHA and raw logs to `Ship`.
5. `Ship` applies the fix commits to the target commit and runs every check that the diff invalidates (`one commit, one result`). Reuse earlier `PASS` results only for checks that the diff does not touch.
6. If a repair proves structurally **Impossible** or requires a change to a public guarantee, stop and escalate to the user.

**Done when:** Every check in the `Verify` set passed on the exact final commit.

## Step 5: Close Issues and record checkpoint (`Ship` session)

1. Update the issue tracker:
   - Close **`Obsolete`** Issues with the commit that deleted or replaced the code.
   - Close **`Covered`** Issues with the commit or proof that already proved the path.
   - Close **`Verify`** Issues with the final commit SHA and raw pass evidence.
   - Keep **`Defer`** Issues open for higher Exposure levels.
2. Record the `Ship` checkpoint per repository rules so the next `ship` starts cleanly from this commit (for example, create an exposure tag such as `ship/<exposure>-<YYYYMMDD>` when requested, or record the commit SHA in the release or PR summary).
3. Send the final [Ship report](references/protocol.md#ship-report) to the user.

**Done when:** `Ship` updated all Issues, recorded the verified commit, and sent the Ship report to the user.
