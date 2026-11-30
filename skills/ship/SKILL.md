---
name: ship
description: >-
  Clear a branch or commit for a target Exposure level (staging, beta, release,
  prod) by triaging accumulated Out-of-Contract Issues and Contract history,
  dropping obsolete or already-covered items, running only the remaining
  required checks, and spawning Fix sessions for failures. Use when the user
  invokes /ship or $ship, or when a session is started with a Ship or Fix brief.
  Discussing or editing this skill does not invoke the workflow.
---

# Ship

Clear code for a target **Exposure** level without rescanning the whole codebase
from zero. Individual `contract-deliver` runs intentionally leave parts of the
product probabilistic and record concrete gaps as Issues. `ship` audits those
open gaps against current code and the target Exposure, discards what is
obsolete or already covered, verifies only what still matters, fixes failures in
isolated **`Fix`** sessions, and records a clean checkpoint for the next `ship`.

Read [references/model-routing.md](references/model-routing.md) before spawning
a session, and [references/protocol.md](references/protocol.md) for triage, Fix
brief, and completion formats.

## Which session you are

- **Invoked from an ongoing discussion:** Confirm the two model slots
  ([model-routing.md](references/model-routing.md#confirm-at-start)), spawn a
  dedicated **`Ship` session** carrying the target ref and Exposure level, share
  its link, and keep the discussion clean. *(Only if you are already in a fresh
  session opened solely for this ship, confirm the two model slots and act
  directly as the `Ship` session.)*
- **Started as the `Ship` session:** Own Steps 1–5. Keep product code read-only;
  spawn a **`Fix` session** whenever product code must be repaired.
- **Started as a `Fix` session:** Repair the exact failing check(s) inside your
  assigned worktree, prove the failed check and any directly affected checks
  pass, commit, and report back to `Ship`.

## Step 1 — Set Exposure & gather history (`Ship` session)

1. Confirm two inputs (ask only if missing):
   - **Target:** branch or commit being cleared (default: current `HEAD`).
   - **Exposure:** where this build is going (e.g., `staging`, `beta`,
     `release` / `prod`).
2. Gather what changed and what was intentionally left unverified:
   - List open Issues in the project's issue tracker (especially `unverified` /
     `Out-of-Contract` gaps and release blockers).
   - Inspect commits since the previous `ship` checkpoint
     (`git log <last-ship-ref>..HEAD`) to read `Contract:` summaries and touched
     paths.
   - Identify any standing cumulative suites the repository requires for this
     Exposure level.

**Done when:** target commit, Exposure level, open Issues, recent commits, and
standing Exposure suites are gathered.

## Step 2 — Triage into 4 buckets (`Ship` session)

Evaluate each open gap against the **current code at the target commit** and the
**target Exposure**, assigning every item one bucket:

| Bucket | Meaning | Action |
|---|---|---|
| **`Obsolete`** | The code or layout the gap referred to was deleted or replaced | Close Issue citing the replacing commit; zero verification |
| **`Covered`** | A later `Contract` or passing test already verified this path on current code | Close Issue citing that proof; zero duplicate run |
| **`Defer`** | Still valid, not required for this Exposure level yet | Keep Issue open with note for a higher Exposure |
| **`Verify`** | Still valid and required for this Exposure level | Add to the active verification set with exact check & pass rule |

Present the compact 4-bucket triage table and `Verify` list (including standing
Exposure suites) to the user ([protocol.md](references/protocol.md#triage-table)).
Once confirmed ("fire"), run Steps 3–5 autonomously.

**Done when:** the user approves the triage disposition and `Verify` set.

## Step 3 — Run deterministic verification (`Ship` session)

1. Execute every check in the approved `Verify` set against the exact target
   commit (in its required environment, e.g., local, cloud lab, staging).
2. A failed check does not stop independent checks—collect the full batch of
   pass/fail results and raw evidence.
3. Any failure that already exists identically on the baseline before the
   included changes is flagged separately for the user rather than silently
   hidden or endlessly repaired.

**Done when:** every check in the `Verify` set has raw `PASS` or `FAIL`
evidence on the exact target commit.

## Step 4 — Fix failures (`Ship` → `Fix` session, only on failure)

Skip this step when Step 3 passes cleanly.

1. For each failure (or coherent group of failures sharing files), spawn a
   **`Fix` session** using the `Fix` model slot in a dedicated
   worktree from the target commit, sending the
   [Fix brief](references/protocol.md#fix-brief) with raw failure evidence and
   the exact check command that must turn green.
2. `Fix` diagnoses, repairs product code, re-runs the failed check(s) plus
   directly impacted checks until green, commits, and returns its commit SHA
   and raw logs to `Ship`.
3. `Ship` brings the fix commit(s) onto the target commit and re-runs every
   check invalidated by the diff (`one commit, one result`—reuse earlier `PASS`
   results only for checks untouched by the fix).
4. Stop and escalate to the user if a fix proves structurally **Impossible** or
   requires changing an existing user-facing guarantee.

**Done when:** every check in the `Verify` set passes on the exact final commit.

## Step 5 — Close Issues & record checkpoint (`Ship` session)

1. Update the issue tracker:
   - Close **`Obsolete`** Issues with the commit that removed/replaced the code.
   - Close **`Covered`** Issues with the commit/proof that already verified them.
   - Close **`Verify`** Issues with the passing commit SHA and evidence.
   - Leave **`Defer`** Issues open for higher Exposure levels.
2. Record the `Ship` checkpoint per repository conventions (e.g., annotate or
   create the exposure/release tag such as `ship/<exposure>-<YYYYMMDD>` when
   requested, or record the verified commit SHA in the release/PR summary) so
   the next `ship` starts cleanly from this commit.
3. Deliver the final [Ship report](references/protocol.md#ship-report) to the
   user.

**Done when:** Issues are updated, the verified commit is recorded, and the user
receives the Ship report.
