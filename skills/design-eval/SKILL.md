---
name: design-eval
description: >-
  Design, audit, calibrate, and revise an objective, anti-gaming eval suite with
  the user for any engineering system. Use when the user invokes /design-eval
  or $design-eval, or builds or revises an eval harness. Discussion or edits of
  this skill do not start the workflow.
---

# Design Eval

Design an evaluation suite that measures real user outcomes without rewarding shortcuts.
Audit it against the real system and calibrate its uncertainty before any team or agent optimizes against it.
This skill works standalone for benchmarks, regression gates, model comparison, or optimization workflows such as `eval-climb`.

Read [`references/protocol.md`](references/protocol.md) for schemas, the audit checklist, and session briefs.
Read [`references/model-routing.md`](references/model-routing.md) before starting a background session.
Read [`references/examples/latency-ratio.md`](references/examples/latency-ratio.md) for a systems-latency example.

## Roles

- **`Author` (active user session):** Read the target codebase and prior failure reports first. Refine `eval_spec.md` with the user one decision point at a time. Start `Auditor` and `Builder` sessions when approved. If no `Auditor` or `Builder` session exists, `Author` performs those tasks.
- **`Auditor` (read-only session):** Inspect `eval_spec.md` against the real system. Report blind spots, gaming paths, state leaks, and false environment assumptions. Never edit product code.
- **`Builder` (isolated session):** Implement the immutable `Eval Command` harness and reset scripts from approved `eval_spec.md`. Run calibration and mandatory checks. Write versioned `eval_manifest.json` and return raw logs to `Author`.
- **`Test Author` (user, or isolated private session):** Write hidden `test` workloads and seeds to `<user-private>/` outside agent workspaces and credentials. No other session receives this transcript or path.
- **`Test Runner` (user-controlled external process):** Calibrate and run hidden `test` on its own private slot outside agent access. Write only aggregate `test` trends and `Hard Gate` status to `<user-private>/test_log.md`.

## Phase 1: Co-Design `eval_spec.md` (`Author` and User)

Read the relevant codebase, telemetry, and incident reports before proposing designs.
Discuss one step at a time and record the agreed design in `<eval_root>/<eval_version>/eval_spec.md`.

### Step 1: Outcome, Boundary, and Reference (`Y`)

1. Define the real user-visible outcome that the system must improve.
2. Set the end-to-end measurement boundary. Include setup, startup, synchronous work, and bounded cleanup so no implementation hides work outside the window.
3. Define the reference (`Y`) for the task: native matched-hardware references, golden outputs, labeled ground truth, or `none`. Never compute `Y` with candidate code.

### Step 2: Input Distribution (`X`), Constraints, and Splits

1. Define realistic operating constraints (resource budgets, load, contention, or domain inputs) matching production use.
2. Include cases that expose known trade-offs (for example: cold against warm, throughput against latency, precision against recall, or cost against quality).
3. Split `X` into visible `train` and optional hidden `test`:
   - Use seeded input variation inside `train` when static fixture memorization is a risk. Paired runs share one `seed` for `base` and `candidate` and record `seed` in `result.json`.
   - Keep hidden `test` inside `<user-private>/`, written by the user or `Test Author`, outside all agent workspaces and briefs.

### Step 3: `Primary Score` and `Hard Gates`

1. Choose one scalar `Primary Score` (continuous or discrete) with an explicit formula, unit, and direction (`lower_is_better` or `higher_is_better`). Avoid arbitrary multi-metric weighted sums.
2. Move non-negotiable invariants into binary `Hard Gates` with an explicit operator (`<=`, `>=`, or `==`), unit, active limit, and numeric margin.
3. Keep gate limits static inside one `eval_version`, or on paired runs use a paired-base-relative ratchet (`candidate` must not worsen beyond `gate_noise` until `target_limit` holds). Never relax correctness or integrity gates.
4. Require deterministic correctness checks (`Gate 0`) for known critical failure modes. A known-broken artifact must fail `Gate 0`. A repaired artifact must pass `Gate 0`.

### Step 4: Anti-Gaming, External Observation, and Isolation

1. Measure cost, resources, and outputs outside the evaluated process whenever possible. Do not grade an implementation from self-reported internal counters alone.
2. Pin reference denominators and logical workload inputs so no implementation dilutes ratios or freezes its own trace as the input.
3. Define slot-scoped resets: reset only resources that the evaluation created inside the assigned slot. Preserve all other resources. Stop if resource ownership is unknown.
4. Require isolated slots for parallel runs (separate state, control plane, storage prefix, and contention domain). Serialize sensitive cases whenever full isolation does not exist.
5. Define `Eval Command` invocation arguments and `result.json` (`base_counters`, `candidate_counters`, numeric gate margins, `seed`, and `eval_version`). Allow candidate diagnostic counters through a read-only telemetry file without editing `Eval Command`.

**Done when:** The user approves `eval_spec.md`, the `Eval Command` contract, `min_detectable_gain`, and `eval_version`.

## Phase 2: Codebase Audit (`Auditor`, or `Author` When Unassigned)

1. Start one or more read-only `Auditor` sessions with the [`Auditor Brief`](references/protocol.md#auditor-brief).
2. `Auditor` inspects the real system against `eval_spec.md` using the [`Audit Checklist`](references/protocol.md#audit-checklist).
3. `Author` resolves every P0 finding and resolves or records user acceptance for every P1 finding before Phase 3.

**Done when:** Zero unresolved P0 findings remain, every P1 finding has resolution or user acceptance, and the user approves `eval_spec.md`.

## Phase 3: Build, Calibrate, and Check (`Builder` and `Author`)

1. Implement the immutable `Eval Command`, fixture generators, and slot-scoped reset and cleanup scripts outside candidate code scope.
2. Emit the exact [`Eval Result JSON`](references/protocol.md#eval-result-json) (`status`: `ok`, `infra_error`, or `case_error`). Keep `Eval Command` independent of any optimizer queue or ledger.
3. Calibrate uncertainty on the baseline artifact first:
   - **Noisy runtime systems:** Run at least three independent paired A/A repeats to measure `uncertainty.band` (maximum absolute paired A/A delta) and write `baseline_result.json`. If `band` exceeds `min_detectable_gain`, tighten isolation or increase inner repeats inside each measurement and recalibrate.
   - **Deterministic discrete benchmarks (such as accuracy or pass rate):** Compute case-sampling uncertainty (such as bootstrap or binomial interval) instead of A/A repeats.
4. Run two mandatory checks before release:
   - **Known-bad check:** Check that a known-broken artifact fails `Gate 0` or the target `Hard Gate`, and that a known-degraded artifact worsens `Primary Score` beyond `uncertainty.band`.
   - **Slot isolation check:** Check that parallel slots send zero cross-slot traffic and that slot resets leave zero leftover state.
5. For hidden `test`: the user or `Test Author` writes `test` in `<user-private>/`. `Test Runner` calibrates `test` on its own private slot (not in `manifest.slots`). The user checks isolation directly. No agent reads `<user-private>/`.
6. Optional **Limit Studies:** Run disposable upper-bound experiments to measure subsystem headroom. Remove all temporary cheat code and record only the measured ceiling table.
7. Write `<eval_root>/<eval_version>/eval_manifest.json` and update `<eval_root>/current_manifest.txt`. Never overwrite a released version directory.

**Done when:** Calibration and both mandatory checks pass on real hardware, and versioned `eval_manifest.json` exists.

## Phase 4: Revise Eval (New Immutable Version)

Run Phase 4 when hidden `test` diverges from `train`, when an implementation exposes a loophole, or when product goals change.

1. Record the user-approved reason for revision in the new `eval_spec.md`. Exclude private `test` numbers or case details.
2. Update `eval_spec.md` through Phases 1 through 3 under a new `eval_version` directory.
3. Recalibrate `Y` (if cases changed) and uncertainty on the current baseline artifact.
4. Never edit a released `eval_version`. Never compare raw scores across different `eval_version` IDs.

**Done when:** The new `eval_version` passes Phase 3 checks and updates `current_manifest.txt`.
