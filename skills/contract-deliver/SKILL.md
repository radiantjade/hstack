---
name: contract-deliver
description: >-
  Deliver one software change under a closed deterministic Contract. Use when
  the user invokes /contract-deliver or $contract-deliver, or when a session
  starts with a Contract or Deliver brief. Discussion or edits of this skill do
  not start the workflow.
---

# Contract Deliver

Full correctness of a feature is probabilistic.
The delivery loop must be deterministic.
Before you build, draw one explicit boundary between **In-Contract** and **Out-of-Contract**.
**In-Contract** lists what this delivery proves deterministically.
**Out-of-Contract** lists what this delivery leaves unverified for `ship`.

Read [`references/model-routing.md`](references/model-routing.md) before you start a session.
Read [`references/protocol.md`](references/protocol.md) for the exact message and record formats.

## Session roles

- **Active discussion session:** Confirm the `Contract` and `Deliver` models per [`model-routing.md`](references/model-routing.md#confirm-at-start). Start one dedicated `Contract` session with a short summary and the target repository. Send the session link to the user so the active discussion stays clean. If you are in a new session opened only for this task, confirm the two models. Then act directly as the `Contract` session.
- **`Contract` session:** Own Steps 1, 3, and 5. Keep this session alive for the full delivery so audit decisions stay consistent. Focus strictly on the Contract. Do not edit product code. Do not manage how `Deliver` executes.
- **`Deliver` session:** Own Steps 2 and 4 in your assigned worktree. Plan how to execute the Contract. Run only **In-Contract** checks and the compile or type checks needed to run them. Leave **Out-of-Contract** paths untouched.

## Step 1: Lock the Contract (`Contract` session and User)

1. Read the codebase first before you ask the user any question.
2. Examine the touched areas to find adjacent paths, shared callers, and hidden dependencies (such as another driver, crash-recovery paths, or related packages).
3. Close two axes only: **What** and **What coverage**. Do not write an implementation spec.
4. Ask concrete boundary questions for as many turns as necessary until both axes are clear. If questions go too far, the user will stop and summarize.
5. Define **What** as the exact observable behavior, numbers, or outputs that prove completion.
6. Define **What coverage** as the **In-Contract** inputs, environments, and failure modes. Put the adjacent paths from step 2 in **Out-of-Contract**.
7. Present the 1-page `Contract` in the format of [`references/protocol.md`](references/protocol.md#contract-format).
8. After the user approves (`fire`), resolve all downstream work without user input unless an item proves structurally **Impossible**.
9. Start the persistent `Deliver` session in a dedicated Git worktree on a new branch from the approved base.
10. Send the locked `Contract`, the base ref, and your session ID to `Deliver`.

**Done when:** The user approved the 1-page `Contract`, and `Deliver` received its brief in an isolated worktree.

## Step 2: Plan execution, build, and prepare checks (`Deliver` session)

1. Plan execution briefly before you edit code. Do not ask the user again. Keep the plan simple and avoid artificial multi-stage graphs.
2. Use one session (`Deliver` directly) by default. Keep all edits in one session when changes touch shared files or need tight internal coordination. Also use one session when changes fit cleanly in one pass.
3. Start parallel worker sessions only when all three conditions below are true:
   - **Disjoint file ownership:** No two active workers edit the same file. If a shared type, interface, or protocol must change, land that boundary in `Deliver` first.
   - **Substantial self-contained unit:** Each worker owns a substantial module, component, crate, or independent test suite. Do not split 1 or 2 small files.
   - **No dependency on active workers:** Each worker can freely read current repository code and landed interfaces anywhere in the repository. A worker must not depend on the unfinished internals of another active worker.
4. Use only a shallow structure: optional shared boundary in `Deliver`, then parallel workers, then integration in `Deliver`.
5. Use the `Deliver` model slot and the [Worker brief](references/protocol.md#worker-brief) for each parallel worker.
6. Make sure that parallel workers obey these limits:
   - Do not edit files outside assigned paths (or use an isolated branch that `Deliver` merges).
   - Do not message `Contract` directly.
   - Do not make the final delivery commit.
7. Implement the change in your worktree and stay inside the scope of the Contract.
8. Prepare one check for each `In-Contract` item (`C1..Cn`). Reuse current scenarios or commands when they measure the item. Write focused tests or scripts when new checks are necessary.
9. Before you run slow or costly checks (such as cloud labs or full benchmarks), send the 1:1 `Check Mapping` ([protocol.md](references/protocol.md#check-mapping)) to `Contract`. Include each `C1..Cn` ID, check path or command, and pass rule.
10. If concrete evidence proves that an `In-Contract` item is impossible under current constraints (such as an OS, kernel, or interface wall), stop at once. Send the raw evidence to `Contract` for escalation to the user.

**Done when:** `Deliver` sent the 1:1 `Check Mapping` (or an `Impossible` proof) to `Contract`.

## Step 3: Audit and freeze checks (`Contract` session, pre-run)

Read each submitted test or script directly.
Judge each `C1..Cn` row against exactly three defect classes:

- **Missing:** An `In-Contract` item or required assertion (such as a digest check) has no check.
- **Invalid:** A check does not observe the stated condition (such as mismatched baseline conditions, a stop after flush completed, or hidden errors).
- **Over-scope:** A check includes `Out-of-Contract` paths or slow suites outside the `Contract`. Tell `Deliver` to remove them.

Stay strictly inside those three classes.
Ignore code style, `Out-of-Contract` edges, and baseline bugs.

Apply two convergence rules so this step stays deterministic without user input:

- **Checklist Lock:** On pass 1, list each defect in a numbered checklist (`#1..#N`) with target, flaw, and fix ([`protocol.md`](references/protocol.md#audit-verdict)). On later passes, examine only whether `#1..#N` pass. Never add `#N+1` unless a fix broke check syntax or execution.
- **Narrow-Literal:** If a Contract phrase allows a direct literal interpretation (`A`) and a wider interpretation (`B`), freeze on `A`. Record `B` as an `Out-of-Contract` gap for Step 5.

When all checks pass audit, reply with **`FREEZE`**.
Include the exact check file paths and their Git blob or SHA-256 hashes (or commit SHA).

**Done when:** `Contract` issued `FREEZE` on the exact check set.

## Step 4: Deterministic run (`Deliver` session)

1. Run the frozen checks on the real build.
2. If a check fails, repair **production code only** and run the checks again until all frozen checks pass.
3. If a frozen check has a defect or environment bug, send the proposed check diff to `Contract` for **`RE-FREEZE`**. Wait for approval that verification strength stays equal before you edit the check.
4. If execution proves an `In-Contract` item structurally **Impossible**, stop and send the raw evidence to `Contract`.
5. Commit your changes on the delivery branch. Put the concise `Contract:` summary in the commit message or PR body.
6. Send `Contract` the final commit SHA, the check file diff status, and the raw pass evidence.

**Done when:** Every frozen check passed on the final commit, and `Deliver` sent the delivery report to `Contract`.

## Step 5: Accept and file Out-of-Contract gaps (`Contract` session)

1. Do three mechanical checks on the final commit:
   - Make sure that frozen check files match the frozen hashes (`git diff` is clean against `FREEZE` or `RE-FREEZE`).
   - Make sure that every `C1..Cn` check shows raw `PASS` evidence on that exact commit.
   - Make sure that no unintended files, exposed secrets, or repository hygiene violations exist.
2. File concrete `Out-of-Contract` product gaps as **Issues** in the issue tracker ([protocol.md](references/protocol.md#file-out-of-contract-issues)). Include unverified adjacent paths, deferred failure modes, and `Narrow-Literal` wider interpretations. Skip trivial noise and file only real gaps that matter for `ship`.
3. Report completion to the user with the branch, the commit SHA, the `In-Contract` results, and the links to filed Issues.

**Done when:** `Contract` accepted the delivery, filed real `Out-of-Contract` gaps as Issues, and sent the final summary to the user.
