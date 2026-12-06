---
name: contract-deliver
description: >-
  Deliver one software change under a closed deterministic Contract. Use when
  the user invokes /contract-deliver or $contract-deliver, or when a session
  starts with an Audit or Deliver brief. Discussion or edits of this skill do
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

- **Active session (Contract author):** Own Step 1 in place with full discussion context. Read the codebase, lock the 1-page **Contract** with the user, and agree the `Audit` and `Deliver` models before `fire`. After `fire`, start one persistent **`Audit`** session with the locked Contract, short decision context, base ref, agreed `Deliver` model, and this origin session ID. Send the `Audit` session link to the user so this discussion stays clean until the final report returns.
- **`Audit` session:** Own Steps 3 and 5, and start and track **`Deliver`**. Start one persistent **`Deliver`** session in an isolated Git worktree on a new branch from the approved base. Keep this session alive for the full post-fire run so audit decisions stay consistent. Do not edit product code. Do not manage how `Deliver` implements changes. Send the final report (or any `Impossible` escalation) back to the origin session.
- **`Deliver` session:** Own Steps 2 and 4 in your assigned worktree. Plan how to execute the Contract. Run only **In-Contract** checks and the compile or type checks needed to run them. Leave **Out-of-Contract** paths untouched. Report only to `Audit`.

## Step 1: Lock the Contract (Active session and User)

1. Read the codebase first before you ask the user any question.
2. Examine the touched areas to find adjacent paths, shared callers, and hidden dependencies (such as another driver, crash-recovery paths, or related packages).
3. Close two axes only: **What** and **What coverage**. Do not write an implementation spec.
4. Ask concrete boundary questions for as many turns as necessary until both axes are clear. If questions go too far, the user will stop and summarize.
5. Define **What** as the exact observable behavior, numbers, or outputs that prove completion.
6. Define **What coverage** as the **In-Contract** inputs, environments, and failure modes. Put the adjacent paths from step 2 in **Out-of-Contract**.
7. Agree the `Audit` and `Deliver` models per [`model-routing.md`](references/model-routing.md#select-at-start) before `fire` (at the start of Step 1 or alongside the `Contract`).
8. Present the Contract in four clean sections ([`references/protocol.md`](references/protocol.md#contract-format)): what changes, `In-Contract` (`C1..Cn` with checks), `Out-of-Contract`, and base and models. Use short, plain, active sentences in the user's language (about 15 to 20 lines total, no dense prose or symbol soup). When the host supports inline HTML (such as `html_render`), render one clean monochrome technical sheet with a simple SVG flow diagram instead of plain text.
9. Ask for approval (`fire`). Use the host question tool (such as `ask_question`, with `fire` first) in text-only hosts. After inline HTML rendering, ask in one short line below the rendered view so the question card does not hide the diagram.
10. After the user approves (`fire`), start one persistent `Audit` session in the target repository (read-only checkout) with the [Audit brief](references/protocol.md#audit-brief). Include the locked `Contract`, 3 to 5 short `Decision context` lines from the discussion, the approved base ref, the agreed `Deliver` model, and this origin session ID.
11. Send the `Audit` session link to the user. Resolve all downstream work without user input unless an item proves structurally **Impossible**.

**Done when:** The user approved the 1-page `Contract`, `Audit` received the `Audit brief`, and the user received the `Audit` session link.

## Step 2: Start Deliver, build, and prepare checks (`Audit` and `Deliver`)

1. `Audit` starts one persistent `Deliver` session in a dedicated Git worktree on a new branch from the approved base. `Audit` sends the [Deliver brief](references/protocol.md#deliver-brief) with the locked `Contract`, `Decision context`, the base ref, and `Audit`'s session ID.
2. `Deliver` plans execution briefly before editing code. Do not ask the user again. Keep the plan simple and avoid artificial multi-stage graphs.
3. `Deliver` can work in one session or start parallel worker sessions when parallel work helps.
4. Before starting parallel workers, consider these conditions:
   - **Disjoint file ownership:** Avoid edits to the same file by two active workers. If a shared type, interface, or protocol must change, land that boundary in `Deliver` first.
   - **Substantial self-contained unit:** Assign each worker a substantial module, component, crate, or independent test suite. Avoid splits of 1 or 2 small files.
   - **No dependency on active workers:** Each worker can freely read current repository code and landed interfaces anywhere in the repository. Keep each worker independent of the unfinished internals of another active worker.
5. Keep parallel work shallow: optional shared boundary in `Deliver`, then parallel workers, then integration in `Deliver`.
6. Use the `Deliver` model slot and the [Worker brief](references/protocol.md#worker-brief) for each parallel worker.
7. Make sure that parallel workers obey these limits:
   - Do not edit files outside assigned paths (or use an isolated branch that `Deliver` merges).
   - Do not message `Audit` or the origin session directly.
   - Do not make the final delivery commit.
8. `Deliver` implements the change in its worktree and stays inside the scope of the Contract.
9. `Deliver` prepares one check for each `In-Contract` item (`C1..Cn`). Reuse current scenarios or commands when they measure the item. Write focused tests or scripts when new checks are necessary.
10. Before running slow or costly checks (such as cloud labs or full benchmarks), `Deliver` sends the 1:1 `Check Mapping` ([protocol.md](references/protocol.md#check-mapping)) to `Audit`. Include each `C1..Cn` ID, check path or command, and pass rule.
11. If concrete evidence proves that an `In-Contract` item is impossible under current constraints (such as an OS, kernel, or interface wall), `Deliver` stops at once. `Deliver` sends the raw evidence to `Audit`, and `Audit` escalates it to the origin session.

**Done when:** `Deliver` sent the 1:1 `Check Mapping` (or an `Impossible` proof) to `Audit`.

## Step 3: Audit and freeze checks (`Audit` session, pre-run)

Read each submitted test or script directly.
Use `Decision context` from the `Audit brief` to interpret scope intent without rereading the origin discussion.
Judge each `C1..Cn` row against exactly three defect classes:

- **Missing:** An `In-Contract` item or required assertion (such as a digest check) has no check.
- **Invalid:** A check does not observe the stated condition (such as mismatched baseline conditions, a stop after flush completed, or hidden errors).
- **Over-scope:** A check includes `Out-of-Contract` paths or slow suites outside the `Contract`. Tell `Deliver` to remove them.

Stay strictly inside those three classes.
Ignore code style, `Out-of-Contract` edges, and baseline bugs.

Apply two convergence rules so this step stays deterministic without user input:

- **Checklist Lock:** On pass 1, list each defect in a numbered checklist (`#1..#N`) with target, flaw, and repair ([`protocol.md`](references/protocol.md#audit-verdict)). On later passes, examine only whether `#1..#N` pass. Never add `#N+1` unless a repair broke check syntax or execution.
- **Narrow-Literal:** If a Contract phrase allows a direct literal interpretation (`A`) and a wider interpretation (`B`), freeze on `A`. Record `B` as an `Out-of-Contract` gap for Step 5.

When all checks pass audit, reply to `Deliver` with **`FREEZE`**.
Include the exact check file paths and their Git blob or SHA-256 hashes (or commit SHA).

**Done when:** `Audit` issued `FREEZE` on the exact check set.

## Step 4: Deterministic run (`Deliver` session)

1. Run the frozen checks on the real build.
2. If a check fails, repair **production code only** and run the checks again until all frozen checks pass.
3. If a frozen check has a defect or environment bug, send the proposed check diff to `Audit` for **`RE-FREEZE`**. Wait for approval that verification strength stays equal before you edit the check.
4. If execution proves an `In-Contract` item structurally **Impossible**, stop and send the raw evidence to `Audit`.
5. Commit your changes on the delivery branch. Put the concise `Contract:` summary in the commit message or PR body.
6. Send `Audit` the final commit SHA, the check file diff status, and the raw pass evidence.

**Done when:** Every frozen check passed on the final commit, and `Deliver` sent the delivery report to `Audit`.

## Step 5: Accept, file Issues, and report back (`Audit` session)

1. Run three mechanical checks on the final commit:
   - Make sure that frozen check files match the frozen hashes (`git diff` is clean against `FREEZE` or `RE-FREEZE`).
   - Make sure that every `C1..Cn` check shows raw `PASS` evidence on that exact commit.
   - Make sure that no unintended files, exposed secrets, or repository hygiene violations exist.
2. File concrete `Out-of-Contract` product gaps as **Issues** in the issue tracker ([protocol.md](references/protocol.md#file-out-of-contract-issues)). Include unverified adjacent paths, deferred failure modes, and `Narrow-Literal` wider interpretations. Skip trivial noise and file only real gaps that matter for `ship`.
3. Send the [Final Delivery Report](references/protocol.md#final-delivery-report) back to the origin session with the branch, commit SHA, `Audit` and `Deliver` session links, `In-Contract` results, and links to filed Issues. If no origin session callback exists, send the report directly to the user.

**Done when:** `Audit` accepted the delivery, filed real `Out-of-Contract` gaps as Issues, and sent the Final Delivery Report back to the origin session.
