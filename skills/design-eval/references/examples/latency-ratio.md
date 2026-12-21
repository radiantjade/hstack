# Example: Storage Latency-Ratio Eval Profile

This example shows how a multi-repository storage system fills `design-eval` for a paired geometric-mean latency-ratio suite.

## Domain Choices

- **Boundary:** End-to-end latency from mount or startup through process exit and bounded background drain.
- **Reference (`Y`):** `reference.kind = "native_latency_sec"` measured once on matched hardware without the storage layer.
- **Trade-off pairs (`X`):** Finite shared cache eviction, cold against warm reuse, sequential scans against small metadata reads, concurrent writes against reads, and cross-node moves.
- **External observers:** OS network byte counters, `/proc/<pid>/status` (RSS), `/proc/<pid>/fdinfo` (`O_DIRECT`), disk extents, and pinned demand denominators (`d_ref_bytes`).
- **Gate 0:** Deterministic concurrency tests that pause inside known race windows so known-corrupt commits fail before scoring.
- **Telemetry channel:** Candidate writes JSON counter increments to `<slot_telemetry_file>`. `Eval Command` merges that file into `candidate_counters` without harness edits.

## Example `eval_manifest.json`

```json
{
  "eval_version": "storage-eval-v1",
  "eval_cmd": "/abs/path/to/storage-eval/harness/run-paired.sh",
  "cleanup_cmd": "/abs/path/to/storage-eval/harness/cleanup-slot.sh",
  "paired": true,
  "slots": ["slot-a", "slot-b"],
  "cases": ["A1", "C1", "C3"],
  "direction": "lower_is_better",
  "score_name": "loss_geomean_ratio",
  "min_detectable_gain": { "unit": "percent", "value": 4.0 },
  "reference": {
    "kind": "native_latency_sec",
    "values": { "A1": 0.85, "C1": 0.90, "C3": 0.72 },
    "d_ref_bytes": { "A1": 524288000, "C1": 18874368, "C3": 12582912 }
  },
  "baseline_artifact": { "repo_public": "<sha>", "repo_private": "<sha>" },
  "baseline_result": "/abs/path/to/storage-eval/storage-eval-v1/calibration/baseline_result.json",
  "uncertainty": { "estimator": "max_abs_paired_aa_delta_pct", "unit": "percent", "band": 2.4 },
  "hard_gates": {
    "gate_0_races": { "operator": "==", "unit": "bool", "limit": true, "ratchet": false },
    "rss_mib": { "operator": "<=", "unit": "MiB", "limit": 512.0, "ratchet": false },
    "rx_amp": { "operator": "<=", "unit": "ratio", "limit": 4.50, "target": 2.00, "ratchet": true, "gate_noise": 0.15 }
  }
}
```
