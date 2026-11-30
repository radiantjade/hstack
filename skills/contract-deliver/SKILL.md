---
name: contract-deliver
description: >-
  Deliver one software-engineering change under a closed deterministic Contract
  while leaving everything outside it intentionally probabilistic. Use when the
  user invokes /contract-deliver or $contract-deliver, or when a session is
  started with a Contract or Deliver brief. Discussing or editing this skill
  does not invoke the workflow.
---

# Contract Deliver

Treat a feature's full correctness as probabilistic and the delivery loop as
deterministic. Before building, draw one explicit line between **In-Contract**
(what this delivery proves deterministically) and **Out-of-Contract** (what
this delivery intentionally leaves unobserved for now, recorded as Issues for
`ship`).

Read [references/model-routing.md](references/model-routing.md) before spawning
a session, and [references/protocol.md](references/protocol.md) for the exact
Contract, Check Mapping, Audit, Commit, and Issue formats.

## Which session you are

- **Invoked from an ongoing discussion:** Confirm the two model slots
  ([model-routing.md](references/model-routing.md#confirm-at-start)), spawn one
  dedicated **`Contract` session** carrying a tight summary of the discussion
  and target repository, share its link, and keep the discussion clean. *(Only
  if you are already in a fresh session opened solely for this work, confirm
  the two model slots and act directly as the `Contract` session.)*
- **Started as the `Contract` session:** Own Steps 1, 3, and 5. Stay persistent
  through the entire delivery so every audit decision keeps continuity. Focus
  strictly on the Contract—do not edit product code or micromanage how
  `Deliver` executes.
- **Started as the `Deliver` session:** Own Steps 2 and 4 inside your assigned
  worktree—including how to execute the Contract. Observe only **In-Contract**
  checks (plus compile/type checks required to run them); leave
  **Out-of-Contract** paths untouched and unobserved.

## Step 1 — Lock the Contract (`Contract` session ↔ User)

1. **Read the codebase first.** Before asking the user anything, inspect the
   touched areas and identify adjacent paths, shared callers, and hidden
   dependencies (e.g., another driver sharing the same module, crash-recovery
   paths, sibling packages).
2. **Close two axes only: _What_ and _What coverage_.** Ask short, concrete
   boundary questions (2–3 turns max) rather than dumping an implementation
   spec:
   - **What:** exact observable behavior, numbers, or outputs that mean done.
   - **Coverage:** which specific inputs, environments, and failure modes go
     **In-Contract**, and which adjacent paths discovered in step 1 go
     **Out-of-Contract**.
3. **Present the 1-page Contract** in the format of
   [references/protocol.md](references/protocol.md#contract-format). Once the
   user confirms ("fire"), treat the user as away—resolve everything downstream
   autonomously unless an item proves structurally **Impossible**.
4. **Launch the persistent `Deliver` session** in a dedicated Git worktree on a
   new branch from the agreed base, passing the locked `Contract`, base ref,
   and your own session ID.

**Done when:** the user has approved the 1-page `Contract` and the `Deliver`
session has received its brief in an isolated worktree.

## Step 2 — Plan execution, build & prepare checks (`Deliver` session)

1. **Plan execution briefly before editing.** Because the `Contract` specifies
   *what* and *at what coverage* (not *how*), decide how to carry it out before
   coding. Do not re-ask the user, and avoid artificial multi-stage plans:
   - **Default — single session (`Deliver` directly):** keep all edits in one
     session whenever changes touch shared files, need tight coordination of
     internal types/state, or fit cleanly in one coherent pass.
   - **Parallel worker sessions — only when all 3 hold:**
     1. **Disjoint file/module ownership:** no two concurrent workers edit the
        same files. If a shared type, interface, or protocol must change first,
        land that boundary in `Deliver` before fanning out.
     2. **Meaningful self-contained slice:** each worker owns a substantial
        module, component, crate, or independent test/scenario suite—never
        micro-split 1–2 small files.
     3. **Independent of other concurrent workers' internals:** workers may
        freely read existing repository code and already-landed interfaces
        anywhere in the repo; only the unfinished internals of another
        currently active worker must not be depended on.
   - **Shallow shape only:** at most `[optional shared boundary in Deliver] →
     [parallel workers] → [Deliver integrates]`. Use the `Deliver` model slot
     and the [Worker brief](references/protocol.md#worker-brief). Workers
     edit only their owned paths (or an isolated branch merged by `Deliver`)
     and never talk directly to `Contract` or make the final delivery commit.
2. **Implement & prepare checks.** Carry out the plan in your worktree, keeping
   edits inside the Contract's scope. Prepare the verification check for every
   `In-Contract` item (`C1..Cn`): reuse existing scenarios/commands where they
   already measure the item; write focused tests or scripts where new
   observation is needed.
3. **Before running slow or costly checks** (e.g., cloud labs, full benchmarks),
   send the `Contract` session the **1:1 Check Mapping**
   ([protocol.md](references/protocol.md#check-mapping)) naming each `C1..Cn`
   item, check path/command, and pass predicate.
4. **Impossible stop:** if you prove with concrete evidence that any
   `In-Contract` item cannot be satisfied under current constraints (e.g., OS,
   kernel, or breaking-interface wall), stop immediately and send the evidence
   to `Contract` to escalate to the user.

**Done when:** the 1:1 Check Mapping is submitted to `Contract` (or an
`Impossible` proof is sent).

## Step 3 — Audit & Freeze checks (`Contract` session, pre-run)

Read every submitted test/script directly and judge each `C1..Cn` row against
exactly three defect classes:

1. **Missing:** an `In-Contract` item or required assertion (e.g., digest check)
   lacks a check.
2. **Invalid:** a check does not actually observe the stated condition (e.g.,
   mismatched baseline/after conditions, killing after flush already completed,
   swallowing errors).
3. **Over-scope:** a check pulls in `Out-of-Contract` paths or slow suites
   outside the `Contract`—tell `Deliver` to strip them out.

Stay strictly inside those three classes. Ignore code style, `Out-of-Contract`
edges, and pre-existing baseline bugs.

Apply two convergence rules so this step stays deterministic without waiting for
the user:

- **Checklist Lock:** on the first audit pass, list every defect as a numbered
  checklist (`#1..#N`) with target item, concrete flaw, and exact fix required
  ([protocol.md](references/protocol.md#audit-verdict)). On follow-up passes,
  check only whether `#1..#N` are satisfied—never append `#N+1` (unless a fix
  broke the check's own syntax/runnability).
- **Narrow-Literal:** if a Contract phrase allows a direct reading (A) and a
  wider reading (B), freeze on the direct literal reading (A) and note (B) as
  an `Out-of-Contract` gap to file at Step 5.

When all items pass, reply **`FREEZE`** with the exact check file paths and
their Git blob/SHA-256 hashes (or commit SHA).

**Done when:** `Contract` has issued `FREEZE` on the exact check set.

## Step 4 — Deterministic Run (`Deliver` session)

1. Run the frozen checks on the real build.
2. On failure, fix **production code only** and re-run until every frozen check
   passes.
   - If a frozen check itself has a bug or environment defect, send the proposed
     check diff to `Contract` for **`RE-FREEZE`** (confirming verification
     strength is preserved) before editing and re-running.
   - If execution proves an `In-Contract` item structurally **Impossible**,
     stop and escalate to `Contract` with raw evidence.
3. Commit your changes on the delivery branch with the concise `In-Contract`
   summary in the commit message (or PR description), and send `Contract` the
   final commit SHA, check file diff status, and raw pass evidence.

**Done when:** every frozen check passes on the final commit and the delivery
report is sent to `Contract`.

## Step 5 — Accept & file Out-of-Contract gaps (`Contract` session)

1. Verify mechanically on the final commit:
   - Frozen check files match the frozen hashes (`git diff` clean against
     `FREEZE` / `RE-FREEZE`).
   - Every `C1..Cn` check shows raw `PASS` evidence on that exact commit.
   - No unintended files, exposed secrets, or repository hygiene violations.
2. File **concrete `Out-of-Contract` product gaps** (adjacent paths intentionally
   left unverified, deferred failure modes, any `Narrow-Literal` wider readings)
   as **Issues** in the project's issue tracker
   ([protocol.md](references/protocol.md#filing-out-of-contract-issues)). Skip
   trivial noise—file only real gaps that matter for later `ship` decisions.
3. Report completion to the user with: branch & commit SHA, `In-Contract` check
   results, and links to any filed `Out-of-Contract` Issues.

**Done when:** the delivery is accepted, real `Out-of-Contract` gaps are filed
as Issues, and the user receives the final summary.
