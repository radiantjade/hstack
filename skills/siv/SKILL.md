---
name: siv
description: >-
  Refine Spec and Validation documents with the user, implement the change from
  Spec alone, and validate the result independently. Use when the user invokes
  /siv or $siv, or when a session starts with a Validator or Implementer brief.
  Discussion or edits of this skill do not start the workflow.
---

# SIV (Spec - Implement - Validate)

Implement software from two clear, user-approved documents: **`Spec`** (what to implement) and **`Validation`** (how to validate that it works in real use).
Give **`Implementer`** only `Spec`, keeping `Validation` hidden from implementation.
Give **`Validator`** both documents with zero implementation history, so validation tests an implementation `Implementer` already trusts without implementer bias or endless perfectionism.

Read [`references/authoring-guide.md`](references/authoring-guide.md) before you start Phase 1.
Read [`references/protocol.md`](references/protocol.md) for briefs, feedback, resume messages, local `.siv/` records, and reports.
Read [`references/model-routing.md`](references/model-routing.md) before you start a background session.

## Roles

- **`Author` (active user session):** Continue in the user's current conversation with full prior history, renaming it with the `Author: ` prefix (`Author: <short title>`) as soon as `/siv` starts. Read the codebase first, then refine `Spec` and `Validation` with the user like a researcher editing a technical paper with an advisor. Agree on models, start one persistent **`Validator`** session (`Validator: <short title>`), and share its link. When `Validator` reports back, present the outcome to the user and send any resume decision back to `Validator`.
- **`Validator` (`xhigh`, read-only product code):** Start one persistent **`Implementer`** session (`Implementer: <short title>`) in an isolated Git worktree from the approved base, sending `Spec` only. Run `Validation` and inspect the committed diff for structural shortcuts against `Implementer`'s exact committed SHA inside a separate detached checkout, manage the fix loop, update local `.siv/deferred-risks.md` when gaps exist, and report back to `Author`.
- **`Implementer` (`high` or `medium`, isolated worktree):** Own reaching full `Spec` readiness without seeing `Validation`. Implement, test, and benchmark freely against `Spec` until confident that every requirement and target works for real users. Do not read `Validator`'s thread or ask for `Validation`. Treat `Validator` as an independent judge that tests your finished work, and treat each failure report as a signal of a structural flaw. Report only to `Validator`.

## Phase 1: Author `Spec`, then `Validation` (`Author` and User)

As soon as `/siv` starts, rename the active session to start with `Author: ` (`Author: <short title>`, keeping its topic if already named and avoiding a duplicate `Author:` prefix) using whatever session-rename mechanism the active harness or host (such as T3 Code) provides. Skip quietly if the host cannot rename the current session.

Read the relevant codebase before you propose or ask.
Inspect touched paths, adjacent callers, existing behavior, and relevant prior design documents.
Carry forward every decision already made before `/siv` started.

Work like an advisor and researcher refining a technical document together:

- **Respect human reading bandwidth:** Discuss one focused piece at a time when the topic has several parts. Briefly note where the current piece sits in the whole flow, then wait for the user's cue to move on or draft the final document.
- **Propose depth and let the user steer:** Propose sensible depth, structure, and candidate wording from codebase facts, and let the user's adjustments set what matters. Ask about the work's target maturity only when it is unclear from the conversation and changes how deep `Validation` needs to go.
- **Offer concrete phrasing to edit:** When an idea is broad (such as "it must be fast"), ask which condition and target matter. Offer a concrete sentence so the user can tighten the text directly.
- **Stay grounded:** Raise only concrete ambiguities or contradictions that change how `Implementer` designs or how `Validator` tests. Skip open-ended lists of theoretical caveats.

### 1a. Author `Spec` (`Implementer`'s lens)

Finish `Spec` before `Validation`, so `Spec` states what to implement rather than how to pass specific tests.
If the user asks a validation question during Phase 1a, answer briefly and return to finishing `Spec`.

1. Write for **`Implementer`**: `Implementer` cannot ask the user questions and fills every blank with its own assumptions. Make goals, external behavior, numeric targets, and real constraints explicit so `Implementer` picks the right architecture from the start.
2. Match depth to the change's size, delta, and structural risk (**proportional depth**). Prefer one sharp principle over a long list of rigid rules, and keep small or local changes brief without inventing extra sections or edge cases. Conversely, for a large, new, or architectural-replacement change, never compress away contracts that `Implementer` would otherwise guess wrong (protocol phases, state transitions, concurrency or fencing rules, idempotency, crash/partial-failure behavior, and numeric bounds). See [`authoring-guide.md`](references/authoring-guide.md#part-2-authoring-spec-implementers-lens).
3. Leave internal code layout (file names, helpers, and unrequested modularity or polish) free unless it changes user behavior, defaults, cost, or tradeoffs, or the user asks for it. When the change is meant to fix or replace an underlying mechanism rather than layer a patch on top, state that intent directly in `Spec`. Keep `Validation` test setups and test-passing hints out of `Spec`.
4. Define scope clearly: what this change covers sets how far `Validation` goes. Add **`Non-goals`** only where `Implementer` could plausibly drift into an adjacent area. Skip obvious complements of the goal, and omit `Non-goals` when no real boundary confusion exists.
5. Keep format and length proportional to the task: a small flag change stays a short prose `Spec`, while a multi-component overhaul can span multiple structured sections with exact protocols, invariants, commands, outputs, and numeric bounds. Put commands, outputs, and snippets in fenced code blocks, and keep normal prose outside code blocks.
6. Draft the complete **`Spec`** document when the user cues it ([`authoring-guide.md`](references/authoring-guide.md#complete-examples)). Complete Markdown is the canonical form; when presenting inline HTML on hosts that support it, render the full document verbatim without summarizing or trimming content to fit one screen or an HTML height limit. Wait for the user's approval before Phase 1b.

### 1b. Author `Validation` (`Validator`'s lens) and start

Enter Phase 1b after the user approves `Spec`.
Completed `Validation` defines the user's trust boundary. Once `Validator` passes it, the user must trust that the validated scope and closely analogous flows work in real use. The user must also see clearly what stays unverified.

1. Follow the same one-piece-at-a-time rhythm as Phase 1a, and wait for the user's cue before moving on or drafting the final document.
2. Write for **`Validator`**: `Validator` has zero implementation context and runs and judges from `Spec` and `Validation` alone. Keep every requirement or numeric constraint tested in `Validation` consistent with `Spec` so `Implementer` is not graded on hidden goals.
3. Design `Validation` by **risk axes, not 1:1 `Spec` mirroring**. Make coverage gaps visible (point out any `Spec` requirement with no `Validation` coverage so the user adds coverage or records a `Deferred Risk`), but do not collapse a multi-part or high-risk mechanism into one happy-path summary row per `Spec` bullet. Match depth to risk: a small change needs only 2-4 focused checks; a high-risk or architectural-replacement change should split each critical subsystem across the risk axes that genuinely apply (realistic user workloads, multi-step state transitions and boundary conditions, concurrency/races, crash or partial-failure recovery, resource bounds or churn endurance, and isolated performance benchmarks).
4. Cover the validation kinds that fit this change ([`authoring-guide.md`](references/authoring-guide.md#part-3-authoring-validation-validators-lens)):
   - **Pass/Fail items:** behavior, integrity, error recovery, or invariants where pass and fail are clear.
   - **Metric targets:** continuous numbers (latency, throughput, memory, or resource overhead) with a concrete environment, isolation protocol, and baseline. Apply the target-relative `gap` stop rule (Phase 3) and add any task-specific physical wall conditions when optimization applies ([`authoring-guide.md`](references/authoring-guide.md#part-3-authoring-validation-validators-lens)).
5. Keep qualitative and quantitative form free: a `Validation` document can be purely qualitative, purely quantitative, or a mix, matching what the user wants validated.
6. Record **`Deferred Risks`** only for real compatibility, operational, or environment risks that the user explicitly chose to defer during the discussion. Keep `Non-goals` out of `Deferred Risks`.
7. Draft the complete **`Validation`** document when the user cues it ([`authoring-guide.md`](references/authoring-guide.md#complete-examples)). Complete Markdown is the canonical form; when presenting inline HTML, render the full document verbatim without compressing suites into dense summary cells to fit a viewport or height limit.
8. Agree on the `Validator` and `Implementer` models per [`model-routing.md`](references/model-routing.md#select-at-start). Ask only for unspecified slots.
9. Make sure Git ignores `.siv/`. If Git does not ignore `.siv/`, add `.siv/` to `.git/info/exclude` locally so tracked repository files stay untouched.
10. After the user approves, start one persistent `Validator` session (`Validator: <short title>`) with the [`Validator brief`](references/protocol.md#validator-brief). Share its session link with the user.

**Done when:** The user approved `Spec`, `Validation`, and models, `Validator` received the `Validator brief`, and the user received the `Validator` session link.

## Phase 2: Blind implementation (`Validator` starts `Implementer`)

1. `Validator` immediately starts one persistent `Implementer` session (`Implementer: <short title>`) in an isolated Git worktree on a new branch from the approved base. `Validator` sends the [`Implementer brief`](references/protocol.md#implementer-brief), containing `Spec` only (zero lines from `Validation`).
2. `Implementer` plans briefly and implements `Spec` without asking the user again.
3. `Implementer` owns reaching full `Spec` readiness before submitting. Write and run your own tests, profiles, or dev benchmarks against `Spec` until confident that every requirement and target works for real users. Do not rely on `Validator` to catch unfinished work.
4. Solve the real problem stated in `Spec` cleanly. Do not exploit loopholes, fabricate favorable test conditions, layer band-aid hotfixes or spaghetti patches instead of fixing the root mechanism in scope, mask faults, bypass stated constraints via side paths, or hardcode around later failure reports.
5. Stay inside `Spec` and respect listed `Non-goals`. When `Implementer` notices a real out-of-scope bug or compatibility risk, `Implementer` records it for `Validator` instead of widening scope.
6. `Implementer` commits on its branch and sends `Validator` the [`Implementation ready`](references/protocol.md#implementation-ready) message (including the dev tests or measurements `Implementer` ran). If `Implementer` cannot meet a `Spec` target cleanly without workarounds (including when a clean root-cause fix conflicts with a `Non-goal` or `Spec` scope), stop and send raw measurements and diagnosis to `Validator`.

**Done when:** `Implementer` committed a solution it is confident satisfies `Spec` and sent `Implementation ready` to `Validator`.

## Phase 3: Independent validation and fix loop (`Validator` and `Implementer`)

1. `Validator` checks out `Implementer`'s exact committed SHA without editing product code. Run all validation builds, harnesses, and tests inside a **separate detached checkout or temporary worktree** of that exact commit. Avoid `Implementer`'s worktree (so temporary harnesses and logs stay hidden from `Implementer`) and avoid a dirty project root.
2. `Validator` executes every item in `Validation` on the real build in the stated environment and **inspects the committed diff** against the base commit (including when every `Validation` item passes, and on every revision round). `Validator` also inspects `Implementer`'s reported dev environment and measurements to spot mismatches against `Spec`. Note any mismatch in feedback or the final report, without demanding extra developer test polish. Record the exact commands, environment, and any operational detail `Validator` chose where `Validation` stayed brief.
3. Judge strictly against **`Spec`, `Validation`, and structural honesty**:
   - Fail the implementation if it fails a `Validation` item, violates a stated requirement or constraint in `Spec`, or crosses a `Non-goal` boundary.
   - Also fail the implementation (even when every `Validation` item passes) if the diff solves the check lazily instead of solving the `Spec` problem cleanly:
     - **Test gaming or overfitting:** special-casing prior feedback conditions or specific inputs, hardcoding around failures, or bypassing stated `Spec` constraints via side paths.
     - **Band-aid or hotfix layering:** piling overrides, duplicated logic, ad-hoc flags, or spaghetti patches on top instead of fixing the underlying mechanism in scope.
     - **Fault masking:** silently swallowing errors, weakening invariants, or adding arbitrary sleeps or retries that hide failure modes so checks appear green.
   - Keep the boundary sharp: ignore code style, naming, file layout, and unrequested modularity or readability polish unless `Spec` requires them. Do not reject an honest alternative design that solves the root problem cleanly, and do not demand features excluded by `Non-goals`.
   - If `Validator` spots a real concern outside `Spec`, `Validation`, and the touched implementation's structural honesty (such as untouched adjacent legacy debt), keep the loop closed and record it as a `Discovered Gap` for Phase 4 instead of adding new demands.
4. **On failure:**
   - On a performance or quantitative metric failure (especially when `Validator`'s measured result diverges materially from `Implementer`'s reported dev measurements), do not wait until `Escalation` to diagnose: capture **observed bottleneck evidence** on the early failing round (such as time-series / per-interval traces, CPU/I/O/lock profiles, or cache/counter deltas) and attach it to `Validation feedback`. Report only observed bottleneck facts, intervals, and raw evidence without dictating internal code structure or implementation approach.
   - Send [`Validation feedback`](references/protocol.md#validation-feedback) to `Implementer` with only the observed failure symptoms, raw measurements, diagnostic bottleneck evidence (on metric failures), or concrete diff shortcut patterns, paired with the affected `Spec` item or intent. When rejecting a structural shortcut, cite the problematic code path and explain why it avoids the root cause without dictating internal file or helper layout. Keep unseen `Validation` items and internal round limits private.
   - `Implementer` treats each failure as evidence of a structural flaw in its design or code. `Implementer` fixes the root cause, tests its fix against `Spec`, commits on its branch, and sends `Implementation ready` again.
   - On re-validation, `Validator` inspects the new diff and tests the fix and directly affected items in a clean checkout of the new commit. Reuse prior passing results only when the new diff leaves them valid.
5. **On stop, scope conflict, or broken `Validation`:**
   - For failing metric targets, evaluate plateau progress by remaining gap to target rather than raw percent change:
     - `gap = |target - measured|`, `gap_closed = (prev_gap - curr_gap) / prev_gap` (applies uniformly to both higher-is-better and lower-is-better metrics).
     - **Fast stop (`2` consecutive rounds):** Escalate immediately if `gap_closed < 20%` for `2` consecutive rounds with **no** newly identified, verifiable evidence from observation or profiling (a concrete newly discovered bottleneck, bug, or previously unshared diagnostic finding justifying another iteration; vague speculation such as "tune parameters further" does not qualify).
     - **Hard plateau cap (`4` consecutive rounds):** Escalate immediately if `gap_closed < 20%` for `4` consecutive rounds even when new concrete evidence exists.
   - Stop and escalate to `Author` ([`Escalation`](references/protocol.md#escalation)) if `Implementer` stops on an unmet `Spec` target, if a clean structural fix conflicts with a `Non-goal` or requires work outside `Spec` scope, if a physical or infrastructure wall is proven or a `Validation` stop rule triggers, if the internal **7-round safety cap** expires, or if a `Validation` item has an error or cannot run.
   - Keep `Validation` intact: do not silently weaken or rewrite `Validation` to force a pass.

**Done when:** Every item in `Validation` passes on the exact final commit with `Spec` satisfied and no structural shortcuts in the diff, or `Validator` sent an `Escalation` to `Author`.

## Phase 4: Local record, report, and resume (`Validator` to `Author` to User)

1. Inspect repository hygiene on the final commit: no unintended files, no exposed secrets, and Git ignores `.siv/`.
2. Update `.siv/deferred-risks.md` ([`protocol.md`](references/protocol.md#local-records)) ONLY when concrete `Deferred Risks` (from `Validation`) or real `Discovered Gaps` (found during implementation or validation) exist. Skip `Non-goals` and keep every entry concise.
3. `Validator` sends the [`Final Report`](references/protocol.md#final-report) back to `Author`.
4. `Author` presents the outcome concisely to the user:
   - **On pass:** branch and commit SHA, validation summary (with key measurements and executed setup), and any `Deferred Risks` or `Discovered Gaps`.
   - **On escalation:** raw evidence, root-cause diagnosis (or broken `Validation` detail), and options for the user to decide.
5. **Resume after escalation:** When the user updates `Validation` or `Spec`, `Author` sends [`Resume`](references/protocol.md#resume) to the **same persistent `Validator` session** with the exact updated text. Express any direction change meant for `Implementer` as an update to `Spec`. Resuming resets the plateau stop counters and the 7-round safety cap. If `Spec` changed, `Validator` forwards ONLY the updated `Spec` to the **same persistent `Implementer` session** (keeping `Validation` hidden) and continues Phase 3 cleanly.

**Done when:** `Author` presented the validated result (or the user chose to stop after escalation) and any real gaps exist concisely in `.siv/deferred-risks.md`.
