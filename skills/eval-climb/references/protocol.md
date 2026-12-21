# Eval Climb Protocol

This file defines scoring rules, schemas, and session briefs for `eval-climb`.

## Gain and Non-Regression Rules

Read `direction` and `uncertainty` (`unit`: `"percent"` or `"absolute"`, `band`) from `eval_manifest.json`.
Map result fields directly: `base_commits = result.base_artifact`, `candidate_commits = result.candidate_artifact`.

For `unit == "percent"` (paired runs):

```text
delta = 100 * (candidate_score / paired_base_score - 1)
```

For `unit == "absolute"`:

```text
delta = candidate_score - base_score    # use paired_base_score if paired, else state.base_score
```

Evaluate `gain` and refactor `non_regression` by `direction`:
- When `direction == "lower_is_better"`: `gain = (delta < -band)`, `non_regression = (delta <= band)`.
- When `direction == "higher_is_better"`: `gain = (delta > band)`, `non_regression = (delta >= -band)`.

When adopting a `Worker` run (`eval-1` and `eval-2`), aggregate per-case candidate values across the two runs. Use geometric mean (`sqrt(v1 * v2)`) for ratio scores or arithmetic mean for additive scores. Then recompute `base_score` from those aggregated case values.

## Engagement and Falsifier

`Orchestrator` computes both from `runs/<run_id>/<eval_id>/result.json`:
- **`engaged`:** Sum of `cases[c].candidate_counters[engaged_counter]` over `target_cases`. Missing key yields `unknown`.
- **`falsifier`:** Evaluates `{metric, cases, quantifier, op, compare_to, value}` against `base_counters` and `candidate_counters`. Set `quantifier` to `"all"` or `"any"`, and set either `compare_to: "paired_base"` or numeric `value`. Missing key yields `unknown`.

## File Schemas

### `project_config.json`

```json
{
  "workspace_dir": ".eval-climb",
  "eval_manifest_pointer": "/abs/path/to/eval/current_manifest.txt",
  "base_branch": "eval/base",
  "repos": { "repo_public": "dev/public", "repo_private": "dev/private" },
  "commit_order": ["repo_public", "lock_sync", "repo_private"],
  "lock_sync_cmd": "<lock sync command or null>",
  "local_checks_cmd": "<targeted local checks command>",
  "standing_commit_approval": true,
  "budget": { "max_runs": 20, "max_hours": 12 },
  "finish_rule": "Deliver winning commits to main only on explicit user instruction."
}
```

### `state.json`

```json
{
  "eval_version": "storage-eval-v1",
  "base_branch": "eval/base",
  "base_commits": { "repo_public": "<sha>", "repo_private": "<sha>" },
  "base_score": 4.07,
  "base_case_values": { "A1": 2.90, "C1": 4.00, "C3": 3.20 },
  "uncertainty": { "unit": "percent", "band": 2.4 },
  "runs_completed": 3,
  "active_runs": [
    {
      "run_id": "2026-12-21-H04-1",
      "kind": "worker",
      "candidate_id": "H04",
      "eval_version": "storage-eval-v1",
      "branch": "eval/exp-2026-12-21-H04-1",
      "worktrees": { "repo_public": "/abs/wt-pub", "repo_private": "/abs/wt-priv" },
      "slot": "slot-a",
      "pinned_base": { "repo_public": "<sha>", "repo_private": "<sha>" },
      "target_cases": ["C1", "C3"],
      "modules": ["repo_private:src/chunks.rs"],
      "session_id": "<session-id>"
    }
  ]
}
```

### `queue.yaml` Entry

Valid `status` values: `ready`, `running`, `stale`.

```yaml
- id: H04
  status: ready
  basis_commits: { repo_public: "<sha>", repo_private: "<sha>" }
  reference_commit: null
  change: "Separate metadata blocks into a dedicated cache slab"
  mechanism: "Prevents bulk scans from evicting small metadata blocks"
  target_cases: ["C1", "C3", "A1"]
  modules: ["repo_private:src/chunks.rs"]
  predict_score: 3.35
  predict_regressions: "write cases <= +3%"
  engaged_counter: "metadata_slab_lookups"
  falsifier:
    metric: "meta_miss_rate"
    cases: ["C1", "C3"]
    quantifier: "all"
    op: ">="
    compare_to: "paired_base"
    value: null
  dependencies: []
  cost: "medium implementation, 1 eval"
```

### `ledger.jsonl` Entry

Valid `outcome` values: `adopted`, `rejected`, `superseded`, `failed`, `cancelled`, `refactored`.
When `outcome` is `failed`, set `failed_reason` to one of: `build`, `local_checks`, `scope_conflict`, `gate`, `not_engaged`, `repeat`, `infra`, `case_error`.

```json
{
  "adopt_id": "adopt-004",
  "eval_version": "storage-eval-v1",
  "run_id": "2026-12-21-H04-1",
  "kind": "worker",
  "candidate_id": "H04",
  "pinned_base": { "repo_public": "<sha>", "repo_private": "<sha>" },
  "candidate_commits": { "repo_public": "<sha>", "repo_private": "<sha>" },
  "engaged_value": 14820,
  "eval_1": { "eval_id": "eval-1", "seed": 1734750000, "paired_base_score": 4.07, "candidate_score": 3.65, "delta": -10.32, "gates_pass": true },
  "eval_2": { "eval_id": "eval-2", "seed": 1734751200, "paired_base_score": 4.05, "candidate_score": 3.66, "delta": -9.63, "gates_pass": true },
  "train_delta": -9.98,
  "outcome": "adopted",
  "failed_reason": null,
  "notes": "C1 4.0s -> 1.9s, C3 3.2s -> 1.7s"
}
```

### `<user-private>/test_log.md` (User Only)

`Test Runner` polls `ledger.jsonl` for new `adopted` and `refactored` rows, runs paired hidden `test` on its own private slot, and appends one row (zero case details or margins):

```markdown
| Timestamp | Eval Version | Adopt ID | Base Commits | Train Delta | Test Delta | Test Band | Test Hard Gates |
|---|---|---|---|---|---|---|---|
| 2026-12-21T14:00Z | storage-eval-v1 | adopt-004 | repo_public:a1b2c3, repo_private:d4e5f6 | -9.98% | -8.90% | 2.60% | PASS |
```

## Session Briefs

### Worker Brief

```markdown
Role: Worker (skill: eval-climb)
Orchestrator session: <session-id>
Run ID: <run-id>
Candidate ID: <id>
Eval version: <eval_version>
Run dir: <workspace_dir>/runs/<run-id>/
Worktrees: <repo_name: worktree path map>
Commit order: <commit_order list>
Lockfile sync command: <lock_sync_cmd or null>
Pinned base commit set: <complete repo: sha map>
Assigned slot: <slot>
Local checks command: <local_checks_cmd>
Eval command: <eval_cmd>

## Assigned Candidate
<paste frozen runs/<run-id>/candidate.yaml verbatim>

## Rules
1. Work only inside the assigned worktrees created by Orchestrator.
2. When reference_commit is non-null, apply those prior commits onto the worktree first.
3. Change only code needed for the candidate inside declared modules. Stop with failed_phase: "scope_conflict" if another module is required.
4. Emit or cite engaged_counter via the project telemetry file.
5. Commit clean snapshots in commit_order, then run local_checks_cmd. Stop with failed_phase and null eval metrics if local checks fail.
6. Run one eval with --eval-id eval-1 and --out <run_dir>/eval-1 on the assigned slot. Stop after this one eval.
7. Never read private paths or edit eval/base, state.json, case_table.md, queue.yaml, or ledger.jsonl.
8. Send Worker Report to Orchestrator.
```

### Worker Report

```markdown
# Worker Report — <run-id> (<candidate-id>)

- **Failed phase:** `none`, `build`, `local_checks`, `eval`, or `scope_conflict`
- **Candidate commit set:** `<complete repo: sha map>`
- **Result file:** `<run_dir>/eval-1/result.json` (or `null`)
- **Diagnostic summary:** <observed case values and counter deltas>
- **Optional next candidate:** `none`, or one complete `queue.yaml` entry with a new ID
```

### Refactor Brief

```markdown
Role: Refactor (skill: eval-climb)
Orchestrator session: <session-id>
Run ID: <run-id>
Eval version: <eval_version>
Run dir: <workspace_dir>/runs/<run-id>/
Worktrees: <repo_name: worktree path map>
Commit order: <commit_order list>
Lockfile sync command: <lock_sync_cmd or null>
Pinned base commit set: <complete repo: sha map>
Assigned slot: <slot>
Local checks command: <local_checks_cmd>
Eval command: <eval_cmd>
Excluded modules (active runs): <module list from state.json>

## Scope
Remove logical defects, duplication, unintended inefficiency, and tangled code in: <target modules>

## Rules
1. Work only inside the assigned worktrees. Do not edit excluded modules.
2. Preserve external behavior and Hard Gate invariants.
3. Commit clean snapshots in commit_order, run local_checks_cmd, and run one eval (--eval-id eval-1).
4. Never read private paths or edit eval/base, state.json, case_table.md, queue.yaml, or ledger.jsonl.
5. Send commit set, diff summary, and `<run_dir>/eval-1/result.json` path to Orchestrator.
```
