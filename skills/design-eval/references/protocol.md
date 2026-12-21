# Design Eval Protocol

This file defines the `eval_spec.md` outline, audit checklist, invocation contract, schemas, and briefs for `design-eval`.

## `eval_spec.md` Outline

Write `<eval_root>/<eval_version>/eval_spec.md` with six sections (add `Revision Note` in Phase 4):

1. `Goal and Boundary`: user-visible outcome and exact start/end boundary.
2. `Reference (Y)`: reference kind, pinned values or ground truth, and hardware or labeling rule.
3. `Inputs (X) and Splits`: operating constraints, trade-off pairs, `train` cases, seed policy, and hidden `test` presence (zero private details).
4. `Primary Score and Hard Gates`: formula, direction, `min_detectable_gain`, gate table, and `Gate 0` checks.
5. `Anti-Gaming and Isolation`: external observers, pinned denominators, slot-scoped resets, and slot isolation.
6. `Invocation and Telemetry`: `Eval Command` arguments and read-only candidate telemetry file path.

## Audit Checklist (`Auditor`)

Check every item against the real system before building the harness:

1. **Boundary leaks:** Can an implementation hide work in setup, teardown, or background queues?
2. **Denominator gaming:** Can an implementation inflate reads, retries, or synthetic traffic to dilute a ratio?
3. **Self-graded counters:** Does any score or `Hard Gate` trust candidate-internal counters over external observation?
4. **Gate 0 determinism:** Do known critical defects fail `Gate 0` without relying on lucky timing?
5. **Reset ownership and leaks:** Does reset remove only slot-owned resources while clearing caches, database rows, profiles, and temporary files?
6. **Codebase mismatches:** Do cache caps, defaults, fallbacks, or reference hardware contradict real code?
7. **Slot cross-talk:** Do parallel slots share any control plane, cache pool, storage prefix, or host bottleneck?
8. **Fixed-duration gaming:** Does a fixed-time workload reward throttling work to keep latency low?
9. **Uncertainty method:** Does calibration match the domain (paired A/A for noisy runtime systems, case-sampling error for deterministic discrete tasks)?
10. **Hidden `test` isolation:** Do hidden `test` files, credentials, slots, and logs stay outside all agent workspaces and briefs?

## `Eval Command` Invocation Contract

```text
<eval_cmd> \
  --eval-version <eval_version> \
  --run-id <run_id> \
  --eval-id <eval_id> \
  --slot <slot_id> \
  --candidate <artifact_id_json_or_path> \
  --out <output_dir> \
  [--base <artifact_id_json_or_path>] \
  [--seed <uint64>]
```

- Omit `--base` only when `paired` is `false`.
- Paired runs use one shared `seed` for both `base` and `candidate` and record `seed` in `result.json`.
- Write one immutable `<output_dir>/result.json`. Never touch optimizer queues, state, or ledgers.

## `eval_manifest.json`

Write to `<eval_root>/<eval_version>/eval_manifest.json`. Update only `<eval_root>/current_manifest.txt`.

```json
{
  "eval_version": "eval-v1",
  "eval_cmd": "/abs/path/to/eval-run.sh",
  "cleanup_cmd": "/abs/path/to/cleanup-slot.sh",
  "paired": true,
  "slots": ["slot-a", "slot-b"],
  "cases": ["case_1", "case_2"],
  "direction": "higher_is_better",
  "score_name": "pass_rate",
  "min_detectable_gain": { "unit": "absolute", "value": 0.03 },
  "reference": { "kind": "golden_labels", "values": { "case_1": "a", "case_2": "b" } },
  "baseline_artifact": { "repo": "<sha>" },
  "baseline_result": "/abs/path/to/eval-v1/calibration/baseline_result.json",
  "uncertainty": { "estimator": "bootstrap_case_ci95", "unit": "absolute", "band": 0.021 },
  "hard_gates": {
    "gate_0_schema": { "operator": "==", "unit": "bool", "limit": true, "ratchet": false },
    "p95_ms": { "operator": "<=", "unit": "ms", "limit": 250.0, "target": 200.0, "ratchet": true, "gate_noise": 10.0 }
  }
}
```

## `Eval Result JSON` (`result.json`)

```json
{
  "eval_version": "eval-v1",
  "run_id": "2026-12-21-run-001",
  "eval_id": "eval-1",
  "status": "ok",
  "slot": "slot-a",
  "seed": 1734750000,
  "base_artifact": { "repo": "<sha>" },
  "candidate_artifact": { "repo": "<sha>" },
  "direction": "higher_is_better",
  "paired_base_score": 0.78,
  "candidate_score": 0.84,
  "cases": {
    "case_1": {
      "base_value": 0.75,
      "candidate_value": 0.85,
      "base_counters": { "retries": 2 },
      "candidate_counters": { "retries": 1, "new_path_entries": 40 }
    }
  },
  "hard_gates": {
    "pass": true,
    "gates": {
      "gate_0_schema": { "pass": true, "base_value": 1, "candidate_value": 1, "effective_limit": 1, "margin": 0, "unit": "bool" },
      "p95_ms": { "pass": true, "base_value": 190.0, "candidate_value": 182.4, "effective_limit": 200.0, "margin": 17.6, "unit": "ms" }
    }
  },
  "error": null
}
```

- Valid `status` values: `ok`, `infra_error`, `case_error`.
- For unpaired runs (`paired: false`), set `base_artifact`, `paired_base_score`, `base_value`, and `base_counters` to `null`.
- For non-`ok` runs, set unavailable numeric fields to `null` and put the failed phase and reason in `error`.
- Every `status: "ok"` result must include every case in `manifest.cases` and every gate in `manifest.hard_gates`.

## Session Briefs

### Auditor Brief

```markdown
Role: Auditor (skill: design-eval)
Author session: <session-id>
Eval spec path: <path to eval_spec.md>
Target system: <paths and pinned artifact_ids>

Perform a read-only audit of eval_spec.md against the real system using all ten Audit Checklist items.
Do not edit files or start external infrastructure.
Return P0, P1, and P2 findings with file:line citations and concrete fixes.
```

### Builder Brief

```markdown
Role: Builder (skill: design-eval)
Author session: <session-id>
Approved spec path: <path to eval_spec.md>
Eval version dir: <eval_root>/<eval_version>/
Target system: <paths and pinned baseline_artifact>

1. Implement immutable Eval Command, fixtures, and slot-scoped reset and cleanup scripts per eval_spec.md.
2. Match the Eval Command invocation contract and Eval Result JSON schema (`ok`, `infra_error`, `case_error`).
3. Do not create or read hidden test paths.
4. Run uncertainty calibration (write baseline_result.json), known-bad check, and slot isolation check.
5. Write immutable eval_manifest.json and return raw logs to Author.
```
