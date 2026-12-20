# SIV Protocol

Templates for briefs, feedback, resume messages, local `.siv/` records, and reports in `siv`.
Keep operational messages (briefs, feedback, escalations, resume, reports) concise and structured.
Complete Markdown is the canonical form of `Spec` and `Validation`. When rendering `Spec` or `Validation` inline as HTML (such as via `html_render`), render the full Markdown verbatim without summarizing, trimming contracts, or collapsing validation cases into dense summary cells to fit a viewport or height limit. Follow the host's default HTML visual style and preview both `dark` and `light` modes before rendering.

## Local records (`.siv/`)

Keep workflow records local under `.siv/` and exclude them from Git.
Before writing the first file in a repository, check whether Git ignores `.siv/`. If Git does not ignore `.siv/`, add `.siv/` to `.git/info/exclude` locally so tracked repository files stay untouched.

Keep `.siv/` minimal:

```text
.siv/
  deferred-risks.md       # concise list of Deferred Risks and Discovered Gaps (only when non-empty)
```

Append concisely to `.siv/deferred-risks.md` only when real gaps exist (skip `Non-goals`):

```markdown
## <short title> (`<branch>` @ `<short-sha>`)
- [Deferred] <concrete unverified environment, path, or failure mode> (`<affected paths>`)
- [Discovered] <real out-of-scope compatibility bug or adjacent risk found during run> (`<affected paths>`)
```

## Validator brief

`Author` sends this brief after approval when starting `Validator: <short title>`:

```markdown
Role: Validator (skill: siv)
Author session: <Author session/thread ID>
Implementer model: <provider / model / options agreed with the user>
Base: <branch> at <base sha> (target repo: <path>)

<approved Spec Markdown verbatim>

<approved Validation Markdown verbatim>

Instructions:
1. Immediately start one persistent Implementer session (`Implementer: <short title>`) in an isolated Git worktree on a new branch from the approved base, using the agreed Implementer model and the Implementer brief.
2. Send Implementer ONLY the approved `Spec`. Keep `Validation` completely private.
3. Never edit product code. Inspect the committed diff against the base commit and run all validation builds, harnesses, and tests against Implementer's exact committed SHA inside a separate detached checkout or temporary worktree (never in Implementer's worktree or a dirty project root).
4. Judge strictly against `Spec`, `Validation`, and structural honesty. Also inspect whether Implementer's reported dev environment and measurements match `Spec` (note any mismatch in feedback or the final report, without demanding extra developer test polish). Fail the implementation if it fails a `Validation` item, violates a stated `Spec` requirement or constraint, crosses a `Non-goal` boundary, or passes via a structural shortcut in the diff (test gaming or overfitting to prior feedback, band-aid or hotfix layering and spaghetti patches that avoid fixing the root mechanism in scope, or fault masking such as silent error swallowing or arbitrary sleeps). Still ignore code style, naming, file layout, and unrequested modularity or readability polish unless `Spec` requires them, and do not demand excluded `Non-goal` features. Record untouched adjacent concerns outside this scope as Discovered Gaps instead of reopening the loop.
5. On failure, return `Validation feedback` with observed symptoms, raw measurements, or concrete diff shortcut patterns, paired with the affected `Spec` item or intent. On performance or quantitative metric failures—especially when measured results diverge materially from Implementer's dev measurements—do not wait until `Escalation`: capture observed bottleneck evidence (time-series / per-interval traces, CPU/I/O/lock profiles, or cache/counter deltas) on the early failing round and include it in `Validation feedback` as observed facts and intervals only (without dictating internal code layout or leaking unseen `Validation` items). When rejecting a shortcut, explain why the diff avoids the root cause without dictating internal layout. Keep unseen `Validation` items and internal round limits private.
6. Stop and send `Escalation` to Author if Implementer stops on an unmet `Spec` target, a clean structural fix conflicts with a `Non-goal` or `Spec` scope, a physical or infrastructure wall is proven, a `Validation` stop rule or the target-relative plateau rule triggers (`gap = |target - measured|`, `gap_closed = (prev_gap - curr_gap) / prev_gap`; stop after 2 consecutive rounds with `gap_closed < 20%` when no newly identified verifiable profiling or observation evidence justifies another iteration, or after 4 consecutive rounds with `gap_closed < 20%` regardless of rationale), the internal 7-round safety cap expires without passing, or a `Validation` item has an error or cannot run.
7. On pass, inspect repository hygiene, update `.siv/deferred-risks.md` only if concrete Deferred Risks or Discovered Gaps exist (skip Non-goals), and send the Final Report back to Author.
```

## Implementer brief

`Validator` sends this brief when starting `Implementer: <short title>` in Phase 2.
Make sure ZERO lines from `Validation` appear in this brief before sending:

```markdown
Role: Implementer (skill: siv)
Validator session: <Validator session/thread ID>
Worktree: <worktree path> on branch <branch> (from <base ref> @ <base sha>)

<approved Spec Markdown verbatim>

Instructions:
1. `Validation` is intentionally withheld from you. Do not read Validator's session or ask for `Validation`.
2. Own reaching full `Spec` readiness on your own before submitting. Implement, write your own tests, profile, and run dev benchmarks freely against `Spec` until you are confident that every requirement and target works for real users. Do not rely on Validator to catch unfinished work.
3. Solve the real problem stated in `Spec` cleanly. Validator inspects your committed diff as well as runtime behavior, and rejects test gaming, band-aid or hotfix layering that avoids fixing the root mechanism in scope, spaghetti workarounds, and fault masking (such as silent error swallowing or arbitrary sleeps) even if checks pass.
4. Stay inside `Spec` and respect any listed Non-goals. If you notice a real out-of-scope compatibility bug or adjacent risk, record it for Validator instead of widening scope.
5. Commit changes on your branch and send `Implementation ready` to Validator with the tests or measurements you ran.
6. If Validator returns failure feedback, treat each failure as a signal of a structural flaw in your design or implementation. Fix the root cause, test your fix against `Spec`, commit, and send `Implementation ready` again.
7. If you cannot meet a `Spec` target cleanly without workarounds (including when a clean root-cause fix conflicts with a Non-goal or `Spec` scope), stop and send your measured numbers and diagnosis to Validator.
```

## Implementation ready

`Implementer` sends this concise message to `Validator` after committing:

```markdown
Status: Implementation ready
Branch / commit: `<branch>` @ `<commit-sha>`
Summary of changes:
- <concise bullet per logical change>
Developer tests and benchmarks run:
- <command, environment, and workload>: <result and key measurements>
Out-of-scope risks noticed (for Validator, do not fix):
- <concrete bug or compatibility risk, or "none">
```

## Validation feedback

`Validator` sends this message to `Implementer` when validation fails or the committed diff contains a structural shortcut.
Include behavioral/metric failures, diagnostic bottleneck evidence (required on performance or quantitative metric failures, especially when dev and validator measurements diverge), structural shortcut rejections, or both as applicable, paired with the affected `Spec` item or intent.
Report only observed bottleneck facts, intervals, and raw evidence; do not dictate internal file or helper layout.
Keep the `Validation` document, passing items, unseen items, and internal round caps private:

```markdown
Verdict: REVISE
Checked commit: `<commit-sha>`

Failed items:
- #1 [<Spec requirement or constraint>]:
  - Observed: <exact failure symptom, exit behavior, or raw measurement>
  - Expected per Spec: <what Spec requires>
  - Diagnostic evidence (for metric/performance failures): <time-series intervals, CPU/I/O/lock profile hotspots, or cache/counter deltas showing where the bottleneck occurs; omit for simple pass/fail bugs>
- #2 [Structural shortcut — <affected Spec requirement or intent>]:
  - Observed in diff: <file/symbol and concrete shortcut pattern (e.g., feedback-fitted special case, band-aid override, spaghetti patch, or silent fault masking)>
  - Why rejected: <how this papers over or games the problem instead of fixing the root mechanism in scope>
  - Expected per Spec: <general property or root-cause fix the implementation must uphold>

Fix the underlying cause, test your fix against Spec, commit on your branch, and send `Implementation ready`.
```

## Escalation

When validation stops without passing, `Validator` sends this report back to `Author`:

```markdown
# Implementation Stopped — <short title>

- Reason: <plateau stop rule triggered (gap_closed < 20% for 2 rounds without new evidence or 4 rounds max) / physical or infrastructure wall proven / Validation stop rule triggered / 7-round safety cap reached / broken or unrunnable Validation item / Implementer stopped on unmet Spec target / clean structural fix conflicts with Spec scope or Non-goal>
- Branch / commit: `<branch>` @ `<commit-sha>` (repo: `<path>`)
- Sessions: Validator <validator link> | Implementer <implementer link>
- Observed evidence:
  - <per-round gap/gap_closed trajectory, profiling/raw measurements, error output, or Validation defect detail>
- Root-cause diagnosis: <concise technical cause>
- Options for user: <adjust Spec target / fix Validation / change approach>
```

## Resume

After the user resolves an `Escalation`, `Author` sends this message to the **same `Validator` session** (express any direction change meant for `Implementer` as an update to `Spec`):

```markdown
Status: Resume
User decision: <concise summary of what changed>
Updated Spec (if changed, else "unchanged"):
<updated Spec verbatim, or "unchanged">
Updated Validation (if changed, else "unchanged"):
<updated Validation verbatim, or "unchanged">

Reset the plateau stop counters and the 7-round safety cap and continue Phase 3 on the existing sessions. If `Spec` changed, forward ONLY the updated `Spec` to Implementer (keep `Validation` hidden).
```

## Final Report

When `Validation` passes cleanly, `Validator` sends this report back to `Author` (or directly to the user if no `Author` callback exists):

```markdown
# Implementation Validated — <short title>

- Branch / commit: `<branch>` @ `<commit-sha>` (repo: `<path>`)
- Sessions: Validator <validator link> | Implementer <implementer link>
- Validation results:
  - V1: PASS (<key observation or metric>)
  - V2: PASS (<key observation or metric>)
- Executed commands and environment:
  - <exact commands, hardware/env, and any operational detail Validator chose where Validation stayed brief>
- Deferred Risks / Discovered Gaps (recorded in `.siv/deferred-risks.md`):
  - <1-line summary per risk or gap, or "none">
```
