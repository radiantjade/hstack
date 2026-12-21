---
name: eval-climb
description: >-
  Run an eval-driven optimization climb over real code with one candidate queue,
  serialized adoption, and a hidden test log. Use when the user invokes
  /eval-climb or $eval-climb, or when a session starts with a Worker or Refactor
  brief. Discussion or edits of this skill do not start the workflow.
---

# Eval Climb

Optimize real code against an immutable `Eval Command` produced by `design-eval`.
Store all candidates in one queue (`queue.yaml`).
Adopt verified gains immediately into one serialized `base` branch (`eval/base`).
Keep hidden `test` outside agent access so the user can detect `train` overfitting.

If no calibrated `eval_manifest.json` exists yet, or when hidden `test` diverges from `train`, run `design-eval` first.
This skill works with any scalar `Primary Score` (`lower_is_better` or `higher_is_better`, percent or absolute uncertainty band).
Read [`references/protocol.md`](references/protocol.md) for gain formulas, schemas, and session briefs.
Read [`references/model-routing.md`](references/model-routing.md) before starting a background session.

## Roles

- **`Orchestrator` (active user session):** Own `eval/base`, `state.json`, `case_table.md`, `queue.yaml`, and `ledger.jsonl`. Never read `<user-private>/`. Never edit product code. Start sessions, judge results, and update shared files.
- **`Worker` (isolated worktree):** Implement one assigned candidate inside the worktree created by `Orchestrator`. Emit or cite the declared `engaged_counter` via the project telemetry file. Commit clean snapshots in project `commit_order`. Run local checks and one `eval`. Send `Worker Report` to `Orchestrator`. Never edit shared state files.
- **`Refactor` (isolated worktree):** Remove defects, duplication, unintended inefficiency, and tangled code from `eval/base`. Exclude modules listed in `active_runs`. Commit in `commit_order`, run local checks and one `eval`, and send `Refactor Report` to `Orchestrator`.
- **`Eval Command` (immutable project script):** Run one `eval` on a pinned `base` commit set and candidate commit set in one isolated slot. Write one immutable `runs/<run_id>/<eval_id>/result.json`. Never edit shared state files.
- **`Test Runner` (user-controlled external process):** Run outside agent credentials, workspace, and manifest slots. Poll `ledger.jsonl` for new `adopted` and `refactored` rows. Run paired hidden `test` on its own private slot and append aggregate `train` and `test` deltas plus `Hard Gate` status to `<user-private>/test_log.md`.

## Workspace Layout

Keep all runtime files in one gitignored directory (default: `.eval-climb/`). Keep `<user-private>/` outside this directory and outside all session briefs.

| Path or branch | Content | Write owner |
|---|---|---|
| `eval/base` | Current adopted commit in each target repository | `Orchestrator` |
| `project_config.json` | Repositories, `commit_order`, manifest pointer, budget, commit approval, finish rule | `Orchestrator` (user approved) |
| `state.json` | Current `eval_version`, `base` commit set, `base_score`, `uncertainty`, `active_runs` | `Orchestrator` |
| `case_table.md` | Cases sorted worst-to-best with `covered: yes/no` against `ready` candidates | `Orchestrator` |
| `queue.yaml` | Single list of `ready`, `running`, and `stale` candidates | `Orchestrator` |
| `ledger.jsonl` | Append-only history of every finished `Worker` and `Refactor` run | `Orchestrator` |
| `runs/<run_id>/candidate.yaml` | Frozen candidate snapshot saved before `Worker` starts | `Orchestrator` |
| `runs/<run_id>/<eval_id>/result.json` | Immutable output of one `Eval Command` invocation | `Eval Command` |
| `<user-private>/test_log.md` | Paired `train` and `test` deltas, `test` uncertainty, and `Hard Gate` status | `Test Runner` (user reads only) |

## Phase 0: Initialize (`Orchestrator` and User)

1. Read the current `eval_manifest.json` from `design-eval` (`eval_version`, `direction`, `paired`, `cases`, `uncertainty`, `eval_cmd`, `cleanup_cmd`, `slots`).
2. Set project inputs with the user and write `project_config.json`:
   - Target repository paths, `commit_order` (for example: public repo, lock sync, private repo), `lock_sync_cmd`, and `base` branch name (default: `eval/base`).
   - User standing approval for creating `eval/base` and local `Worker` commits inside target repositories.
   - Initial `base` commit set covering every target repository.
   - Workspace directory, `eval_manifest` pointer path, `local_checks_cmd`, models (`Worker`, `Refactor`), budget limit, and finish rule.
3. Check that Git ignores the workspace directory.
4. Load initial `base_score` and `base_case_values` from `manifest.baseline_result` when `baseline_artifact` matches the initial `base` commit set. Otherwise, run one baseline calibration `eval` first.
5. Write initial `state.json`, generate `case_table.md`, and populate initial `queue.yaml`.

**Done when:** `project_config.json`, `state.json`, `case_table.md`, and initial `queue.yaml` exist.

## Phase 1: Refresh Queue and Select (`Orchestrator` and User)

1. Check `eval_version` against the configured manifest pointer. If `eval_version` changed, stop new dispatch, mark active old-version runs `superseded` as they return, mark `ready` candidates `stale`, and update `state.json` (`eval_version`, `base_score`, `base_case_values`, `uncertainty`) against the new manifest while keeping `active_runs` intact.
2. Refresh `queue.yaml` only when new evidence arrives (Phase 0 ends, a run ends, `eval/base` changes, or the user adds facts).
3. When `eval/base` changes, recompute `case_table.md` sorted worst-to-best with `covered: yes/no`. Mark a `ready` candidate `stale` when the adopted diff touched its declared `modules`.
4. Resolve `stale` candidates before dispatch. `Orchestrator` never dispatches a `stale` candidate. The user updates each `stale` candidate to `ready` or removes it.
5. Inspect `case_table.md` (especially top uncovered cases) and `ledger.jsonl`, and ask: "If `queue.yaml` were empty, what change would improve `Primary Score` the most right now?"
   - A candidate may replace or remove part or all of the current codebase, including earlier adopted changes.
   - Add any new proposal to `queue.yaml` (or leave empty if an existing `ready` candidate is already best).
6. Present all `ready` candidates in one comparison table (new, queued, follow-up tuning, and repair candidates). Select the next candidate with the user, or follow the user-approved batch order. Stop dispatch when the user stops, budget ends, or no `ready` candidate with satisfied `dependencies` remains.
7. Before starting any `Worker` (single or parallel), check isolation:
   - Status is `ready`, every listed prerequisite adoption exists in `ledger.jsonl`, and `modules` do not intersect any active run (`Worker` or `Refactor`).
   - Parallel candidates touch disjoint `target_cases` and disjoint `modules`, do not depend on one another, and each receives an unused `slot`.
8. Create isolated worktrees on `eval/exp-<run_id>` from pinned `base` across every repository. Register the run (`run_id`, `eval_version`, `worktrees`, `slot`, `modules`) in `state.json` (`active_runs`). Set `queue.yaml` status to `running` and write `runs/<run_id>/candidate.yaml`.

**Done when:** `Orchestrator` registered each run in `state.json` and started each `Worker` with its [`Worker Brief`](references/protocol.md#worker-brief).

## Phase 2: Implement and Evaluate (`Worker`)

1. Work only inside the assigned worktrees created by `Orchestrator`.
2. When `candidate.yaml` has a non-null `reference_commit`, apply those prior commits onto the worktree first.
3. Change only the code necessary for the assigned candidate inside declared `modules`. If a required change touches an undeclared module, stop and report `failed_phase: "scope_conflict"` with `null` eval metrics.
4. Emit or cite `engaged_counter` via the project telemetry file so `result.json` proves execution.
5. Commit clean snapshots across every repository in `commit_order` (running `lock_sync_cmd` in sequence), then run `local_checks_cmd`. On local failure, stop and report `failed_phase` with `null` eval metrics.
6. Run one `eval` with `--eval-id eval-1` and `--out <run_dir>/eval-1` on the assigned `slot`. Stop after this one `eval`.
7. Send [`Worker Report`](references/protocol.md#worker-report) with the complete candidate commit set, `result.json` path, and at most one optional follow-up or repair candidate in `queue.yaml` format.

**Done when:** `Worker` committed clean snapshots, ran local checks and one `eval` (or stopped on failure), and sent `Worker Report`.

## Phase 3: Judge and Update State (`Orchestrator`)

Serialize all Phase 3 updates in `Orchestrator`.
Check every incoming result in exact order (apply the same order to `confirmation` runs):
1. If `failed_phase` is not `none`, skip `result.json` checks and apply rule 3.
2. Check `result.json` `eval_version` against `state.json`. If it differs, apply rule 1 (`superseded`).
3. Check identity (`run_id`, `eval_id`, `slot`, `base_artifact`, `candidate_artifact`, `direction`). On mismatch, treat as `case_error` (rule 3).
4. If `status` is `infra_error`, apply rule 2. If `status` is `case_error`, apply rule 3.
5. When `status` is `ok`, check complete `cases` and `hard_gates` sets, valid numeric scores (zero counters are valid), and score consistency. Fail closed as `case_error` on inconsistency.

Apply the first matching rule:

1. **Old `eval_version`:** Do not adopt. Remove from `queue.yaml`. Record `superseded` in `ledger.jsonl`.
2. **`infra_error`:** Retry once with a fresh `eval_id` on the same commit sets after clearing the fault. If the retry also returns `infra_error`, remove from `queue.yaml`, record `failed` (`reason: "infra"`) in `ledger.jsonl`, and report to the user. Never retry product crashes or timeouts.
3. **Local failure, `scope_conflict`, `case_error`, `Hard Gate` failure, or `engaged` is `0` or `unknown`:**
   - Do not adopt. Remove from `queue.yaml`. Record `failed` (with `reason`) in `ledger.jsonl`.
   - Never mark a candidate falsified when `engaged` is `0` or `unknown`, or on `scope_conflict`.
   - Add any concrete `Worker` repair candidate to `queue.yaml` under a new ID with `reference_commit`.
4. **Moved `base` (current `state.json` `base_commits` differ from pinned `base`):**
   - Do not adopt. Remove from `queue.yaml`. Record `superseded` in `ledger.jsonl`.
   - If the run satisfied `gain` against its pinned `base`, add a new `ready` candidate with `reference_commit` to `queue.yaml`.
5. **Verified `gain` (beats uncertainty band in `direction`, passes all `Hard Gates`, and `engaged > 0`):**
   - Run one `confirmation` `eval` (`eval-2`) on the exact same commit sets in an isolated slot. Check `eval-2` with the five-step sequence above.
   - Immediately before adopting, check again that `eval_version` and `state.json` `base_commits` still match pinned values. If either changed, apply rule 1 or rule 4 (`superseded`).
   - `confirmation` passes only if `eval-2` also satisfies `gain`, passes all `Hard Gates`, and has `engaged > 0`.
   - If `confirmation` fails, remove from `queue.yaml`, record `failed` (`reason: "repeat"`) with both `eval_id` records in `ledger.jsonl`, and add any `Worker` follow-up candidate to `queue.yaml`.
   - If `confirmation` passes:
     1. Fast-forward `eval/base` in each repository to the candidate commit set.
     2. Update `state.json` with new `base_commits`, updated `base_score`, and updated `base_case_values` from `eval-1` and `eval-2`.
     3. Remove from `queue.yaml` and append `adopted` (with `adopt_id` and both `eval_id` records) to `ledger.jsonl`. (If interrupted mid-step, stop and reconcile `eval/base`, `state.json`, and `ledger.jsonl` with the user before resuming.)
     4. Add any `Worker` follow-up tuning candidate to `queue.yaml` under a new ID against the new `base`.
6. **Non-gain (`Hard Gates` pass, `engaged > 0`):**
   - Remove from `queue.yaml`. Record `rejected` in `ledger.jsonl`.
   - Evaluate `falsifier` from `base_counters` and `candidate_counters`. If triggered, mark `ready` candidates sharing those `target_cases` and diagnostic assumption as `stale`.
   - Otherwise, add any concrete `Worker` repair or refinement to `queue.yaml` under a new ID with `reference_commit`.
7. Remove only this `run_id` from `active_runs` in `state.json`. Release only its assigned `slot` via `cleanup_cmd`.
8. Remove only the worktrees and branches that this run created. Preserve any resource referenced by another active run or queued `reference_commit`. Never remove `eval/base` or unrelated branches. Stop cleanup if a worktree contains uncommitted changes.
9. Return to Phase 1.

**Done when:** `Orchestrator` recorded the verdict, updated shared files, cleaned up only this run's unreferenced resources, and returned to Phase 1.

## Side Track: Refactoring (`Refactor` Session)

Code cleanup is maintenance, not an optimization candidate.

1. Start `Refactor` only when the user asks, on modules disjoint from all `active_runs`.
2. Allocate an unused `slot`, create worktrees on `eval/refactor-<run_id>` from current `eval/base`, and register `run_id` (`kind: "refactor"`) and `modules` in `state.json` (`active_runs`).
3. `Refactor` edits only its target modules, commits in `commit_order`, runs `local_checks_cmd`, and runs one `eval` (`eval-1`) against its pinned `base`.
4. `Orchestrator` applies the same result checks, `infra_error` retry, and moved-base (`superseded`) rules as Phase 3.
5. Adopt without confirmation when all `Hard Gates` pass and `eval-1` shows no regression beyond `uncertainty.band`.
6. Update `eval/base`, `state.json` (`base_commits`, `base_score`, `base_case_values`), and append `refactored` (with exact score delta) to `ledger.jsonl`. If rejected, append `rejected`.
7. Remove only this `run_id` from `active_runs`, release only its `slot`, and clean up only this run's worktrees and branches.

## Phase 4: Finish and Handoff (`Orchestrator` and User)

1. Enter Phase 4 only after dispatch stops and every run in `active_runs` finishes or cancels. For each cancelled run, record `cancelled` in `ledger.jsonl` and remove it from `queue.yaml`. Then remove its `run_id` from `active_runs` and release its slot and worktrees.
2. Check that no active worktree contains uncommitted changes.
3. Present the final summary: initial and final `base` commit sets, `Primary Score` history per `eval_version`, adopted changes, and `ledger.jsonl`. Remind the user to inspect `<user-private>/test_log.md`.
4. Deliver winning `eval/base` commits into the repository delivery branch only on explicit user instruction per `project_config.json`.

## Hidden Test Monitoring (User Only)

1. Only the user reads `<user-private>/test_log.md`. Agents never read `test` definitions, deltas, noise, or gate status.
2. When `train` improves while `test` stalls or worsens beyond `test_noise`, the user can stop the climb and run `design-eval` Phase 4 to release a new `eval_version`.
