# Authoring Guide (`Author`, `Spec`, and `Validation`)

Writing well means matching depth to the change's size, delta, and structural risk—neither bloating a small change nor compressing a large architectural overhaul into a thin summary.
A bloated rule list on a small change hides what matters and pushes agents into mechanical box-checking.
A compressed one-page summary on a major subsystem replacement leaves critical state transitions, concurrency rules, and failure contracts unspecified so `Implementer` guesses wrong and `Validation` misses real production failures.
Strong technical prose is crisp, direct, and proportional to the task.

This guide shows good and bad practice by aspect across three parts: how `Author` converses with the user, how `Author` writes `Spec` for `Implementer`, and how `Author` writes `Validation` for `Validator`.
Finished examples spanning small, focused-system, and large architectural changes appear at the end.

---

## Part 1: Conversing with the User (`Author`'s rhythm)

`Author` works like a researcher drafting a technical paper with an advisor.
`Author` inspects the codebase, proposes sensible depth and wording, and lets the user adjust what matters.
Bring up work maturity only when it is unclear from the conversation and changes how deep `Validation` needs to go.

### Aspect 1: Pacing with grounded proposals

Discuss one focused point at a time and orient lightly on where it sits in the whole flow. Share one grounded recommendation from the codebase and ask what the user thinks. Wait for the user's cue before moving on or drafting the final document.

- **Good:**
  ```text
  For `Spec`, three areas need alignment: CLI flags, relay-drop fallback, and
  scope boundaries. Starting with relay-drop fallback: right now `transfer.rs`
  retries forever with exponential backoff. I suggest capping retries at 30 s
  and exiting non-zero with a clear timeout message so scripts do not hang.
  How does that sound?
  ```
- **Bad (wall of questions and rushing):**
  ```text
  Here is the full 60-line draft of `Spec` covering CLI flags, fallback,
  timeouts, logging, and 12 edge cases. Please answer all 8 open questions
  below so we can move straight to `Validation` and start implementing.
  ```
- **Bad (ungrounded menu of options):**
  ```text
  For relay-drop fallback, pick one: A) retry 30 s then fail, B) fail fast
  immediately, C) retry forever with a warning, or D) make it configurable.
  ```
- **Why:** Humans lose focus when handed a wall of decisions or bare option menus. Sharing current code behavior plus one reasoned proposal lets the user agree or steer fast.

### Aspect 2: Turning vague intent into sharp phrasing

When the user states a broad goal, ask what condition and target matter and offer concrete wording the user can edit directly. Skip unsolicited lists of theoretical caveats.

- **Good:**
  ```text
  You mentioned `status` should feel instant even offline. Would this wording
  capture what you want for `Implementer`?
  "When the daemon cannot reach the coordinator within 500 ms, `status` prints
  cached local state with an `offline` marker instead of blocking."
  ```
- **Bad (passive echo):**
  ```text
  Got it. I will write: "`status` must feel instant and handle offline smoothly."
  ```
- **Bad (unsolicited warning dump):**
  ```text
  Before we design `status`, note five physical limits of TCP timeouts, DNS
  caching, kernel socket buffers, clock skew, and stale read anomalies that
  could affect offline behavior.
  ```
- **Why:** Echoing vague words pushes ambiguity down to `Implementer`. Dumping unasked caveats creates noise. Proposing one crisp candidate sentence lets the user steer precision directly.

---

## Part 2: Authoring `Spec` (`Implementer`'s lens)

Keep **`Implementer`'s character** in mind: `Implementer` sees ONLY `Spec`, cannot ask the user questions, and fills every blank with its own assumptions.
Every line in `Spec` exists to guide `Implementer` toward the right design without hinting at how to game `Validation`.

### Aspect 1: Insightful clarity over rule bloat

When an underlying principle or tradeoff settles many cases at once, express that principle directly. Keep simple changes plain without inventing grand principles.

- **Good:**
  ```text
  Webhook delivery must be idempotent per event ID across retries and worker
  restarts, so at-least-once transport never produces duplicate billing charges.
  ```
- **Bad:**
  ```text
  Handle webhook retries cleanly and robustly. Make sure edge cases, network
  glitches, and worker crashes are properly managed without issues.
  ```
- **Why:** One clear invariant tells `Implementer` the exact property the design must uphold. Vague quality slogans leave every failure mode open.

### Aspect 2: General targets and constraints (no single-benchmark anchoring)

Put every real requirement, numeric target, and cost constraint that `Implementer` will be graded on inside `Spec`. Phrase targets around the real general requirement rather than one narrow test command.

- **Good:**
  ```text
  Cold startup of a 5-6 GB Python ML environment on a 4 vCPU client (from
  `claim` completion through process exit) must finish within 5.0 s, and total
  bytes downloaded must stay within 1.5x of logical block bytes read.
  ```
- **Bad (hiding real bounds):**
  ```text
  Cold startup of persisted environments must be fast and avoid downloading too
  much extra data.
  ```
- **Bad (anchoring `Spec` to one narrow benchmark):**
  ```text
  `uv run python -c "import torch"` must finish within 5.0 s after claim.
  ```
- **Why:** Hiding `1.5x` or the timing span grades `Implementer` on unseen rules. Anchoring `Spec` to one single command (`import torch`) invites `Implementer` to optimize only for that one workload instead of solving cold reads in general.

### Aspect 3: External behavior, structural intent, and internal freedom

Lock what changes user-visible behavior, CLI syntax, outputs, defaults, and error UX. Leave internal file names, structs, helpers, and unrequested modularity or polish free for `Implementer` unless the user specifically asks for them. When the goal is to fix or replace an underlying mechanism rather than patch around it, state that structural intent directly so `Validator` can enforce it cleanly.

- **Good (behavior + structural intent without micromanaging layout):**
  ```text
  When `POST /v1/jobs` receives a duplicate `Idempotency-Key` within 24 hours
  with the same payload, return `200` with the original job ID. When the same
  key arrives with a different payload, return `409 Conflict`.
  Enforce deduplication atomically at the persistence layer rather than via an
  in-memory wrapper that loses state across restarts or concurrent workers.
  ```
- **Bad (micromanaging internal layout):**
  ```text
  Create `src/api/idempotency.rs` with a `KeyStore` trait, an `Arc<RwLock<HashMap>>`
  cache, and a `fn check_duplicate(key: &str)` helper.
  ```
- **Why:** Stating behavior and root-cause intent prevents band-aid workarounds without tying `Implementer`'s hands on code layout or forcing unrequested refactoring.

### Aspect 4: `Non-goals` (confusing boundaries only)

Look critically at `Implementer`: where could `Implementer` plausibly wonder "should I touch this too?" Fence only those real boundary traps. Skip obvious complements of the goal, and omit `Non-goals` when no real confusion exists.

- **Good:**
  ```text
  Non-goals:
  - Do not install, log in, or restart the host Tailscale daemon; read its
    status only.
  - Do not migrate existing rows in `legacy_sessions`; apply the new token
    format to newly issued sessions only.
  ```
- **Bad (obvious complement of the goal):**
  ```text
  Non-goals:
  - Do not add `--yaml` or `--xml` output formats (goal is adding `--json`).
  - Do not change unrelated subcommands such as `auth` or `logs`.
  ```
- **Why:** Writing the literal complement of the goal adds filler. Useful `Non-goals` answer real borderline questions `Implementer` faces in adjacent code.

### Aspect 5: Proportional depth (never bloat small changes, never compress large overhauls)

Match `Spec` length and contract precision to the change's size, delta, and structural risk—and to where the user focuses attention. Never compress a multi-component protocol or architectural replacement to fit one page or an HTML viewport limit.

- **Good (small/local change):** Half-page prose `Spec` locking exact CLI flags, JSON schema, and exit codes, with zero boilerplate sections.
- **Good (large architectural overhaul):** Multi-section `Spec` that leaves internal code layout free while explicitly locking every contract `Implementer` would otherwise guess wrong: data model invariants, protocol phases, CAS rebase vs lease-fencing (`409`) conflict rules, idempotency and orphan cleanup, crash-replay behavior, lifecycle edge cases, and numeric targets.
- **Bad (bloating a small change):** Expanding a minor CLI flag tweak into a multi-page document with empty sections and invented failure modes.
- **Bad (over-compressing a major overhaul into a one-page summary):**
  ```text
  Nodes upload packs directly to object storage and send a compact diff. Server
  merges affected shards outside DB locks and commits the root via CAS.
  ```
  (Omits compaction-rebase vs lease-fencing `409`, retry idempotency, orphan GC, and zero-override precedence—forcing `Implementer` to guess on every production failure mode.)
- **Why:** Brevity means cutting filler, never deleting real contracts. For large structural replacements, every omitted invariant becomes a silent guess by `Implementer`.

---

## Part 3: Authoring `Validation` (`Validator`'s lens)

Keep **`Validator`'s character** in mind: `Validator` has zero implementation history and must run and judge from `Spec` and `Validation` alone.
The scope locked in `Spec` sets how far `Validation` goes. Once `Validation` passes, the user must trust that this scope and closely analogous flows work in real use.
`Validator` already inspects the committed diff for structural shortcuts (test gaming, band-aid or spaghetti patches, and fault masking) by default, so do not pad `Validation` with boilerplate items like "no hacks" or "write clean code".

### Aspect 1: Concrete user reality over vague phrasing

Turn broad phrases like "test in a realistic environment" into exact user steps, inputs, and target hardware. `Validator` then executes real flows without guessing setup or adding artificial preconditions.

- **Good:**
  ```text
  Environment: local staging compose stack with Postgres 16 and Redis 7.
  Steps:
  1. Send two concurrent `POST /v1/jobs` requests with identical
     `Idempotency-Key` and body.
  2. Kill the worker mid-job, restart it, and send the same request a third time.
  ```
- **Bad:**
  ```text
  Test idempotency under realistic failure conditions and confirm duplicates do
  not happen.
  ```
- **Why:** Concrete steps remove ambiguity cleanly without needing a long ban list of forbidden test shortcuts.

### Aspect 2: Risk axes over 1:1 `Spec` mirroring

Never build `Validation` by mechanically mapping each `Spec` bullet to one happy-path summary row.
Match depth to risk: a small change needs only 2-4 focused checks; a high-risk subsystem replacement should split each critical mechanism across the risk axes that genuinely apply to it:

- **Realistic user workload:** representative file trees, data sizes, real tool flows, and persisted state—not only toy synthetic inputs.
- **Multi-step state transitions and boundaries:** chained overwrites/deletes/truncates, branching history, online resize, and precedence rules.
- **Concurrency and races:** simultaneous readers and writers, background compaction/GC racing live traffic, and lease fencing (`409`).
- **Crash, partial failure, and recovery:** `kill -9`, daemon restart mid-operation, network drops with retry idempotency, and orphan cleanup.
- **Resource bounds and churn endurance:** RSS/FD caps on constrained hardware and sustained churn to catch leaks or plateaus.
- **Isolated performance benchmarks:** explicit cold-cache reset steps, tier hit-counter checks, and a clear stop rule when metrics apply.

Apply only the axes that fit the change—never invent concurrency or endurance suites for a simple local edit.

- **Good (splitting one high-risk async commit mechanism across its real failure axes):**
  ```text
  - V4.1 (Non-blocking commit & reclamation): Write >= 4 GiB, run async commit
    (returns <= 500 ms); verify cow.log reclaims to 0 B once upload finishes.
  - V4.2 (Multi-commit overwrite/delete chain under throttle): Throttle upload
    to 10 MB/s; rapidly run overwrite -> commit v1, overwrite -> commit v2,
    delete/truncate -> commit v3, recreate -> commit v4 on the same 64 MiB
    file; verify all four commits check out bit-exact after upload finishes.
  - V4.3 (Burst commits & FD cap): 100 rapid commits in < 30 s keep open FDs
    <= 16 per box with sampled commits bit-exact.
  - V4.4 (Crash mid-COW / mid-upload): Inject kill -9 mid-overwrite with 3
    queued commits; restart replays cow.log safely and all commits verify.
  ```
- **Bad (lazy 1:1 summary cell cramming one subsystem into two lines):**
  ```text
  | V4 | Async Commit & CBW | After >= 4 GiB write, commit <= 500 ms; overwrite
       mid-upload -> cow.log returns to 0 B. 100 rapid commits <= 16 FDs.
       kill -9 recovers. |
  ```
- **Why:** A 1:1 summary table hides multi-step state transitions, race timing, crash conditions, and exact pass criteria behind compressed keywords, so `Validator` guesses loosely or misses the failure modes that break in production.

### Aspect 3: Pass/Fail items vs Metric targets

Separate clear Pass/Fail behavior checks from continuous Metric targets (latency, throughput, or resource budgets) that need a concrete baseline and stop rules. Include Metric targets only when the change actually involves continuous metrics.

Define metric plateau stop rules using remaining gap to target—never raw percent change—combined with an evidence gate:
- `gap = |target - measured|`, `gap_closed = (prev_gap - curr_gap) / prev_gap` (uniform across higher-is-better and lower-is-better metrics).
- **Fast stop (`2` consecutive rounds):** Escalate if `gap_closed < 20%` for `2` consecutive rounds without newly identified, verifiable evidence from observation or profiling (a concrete newly found bottleneck, bug, or previously unshared diagnostic finding; vague speculation like "tune parameters further" does not qualify).
- **Hard plateau cap (`4` consecutive rounds):** Escalate if `gap_closed < 20%` for `4` consecutive rounds regardless of rationale, alongside immediate escalation on a proven physical or infrastructure wall and the overall 7-round safety cap.

- **Good (behavioral change, Pass/Fail only):**
  ```text
  - V1. Concurrent duplicate `POST /v1/jobs` requests return `200` with the same
    job ID and insert exactly one row in `jobs`.
  - V2. Reusing an `Idempotency-Key` with a different JSON body returns `409`.
  ```
- **Good (performance change, Pass/Fail + Metric targets + stop rule):**
  ```text
  Pass/Fail:
  - V1. Query results on the 1M-row fixture match the unindexed baseline rows.

  Metric targets:
  - V2. p95 search latency over the fixed 1,000-query fixture
    (`tests/fixtures/search-queries-1k.jsonl`) on a 4 vCPU node stays within
    40 ms with RSS memory under 512 MiB.
  - Stop rule: Default target-gap stop rule (`gap = |target - measured|`,
    `gap_closed < 20%` for 2 consecutive rounds without new verifiable
    profiling evidence, or 4 consecutive rounds max), or immediate escalation
    if profiling proves disk IOPS saturation.
  ```
- **Bad (vague metric or raw-percent stop rule):**
  ```text
  - V1. Search feels fast on large datasets.
  - Stop rule: Stop if two consecutive rounds improve latency by less than 10%.
  ```
- **Why:** Raw percent change distorts progress by distance from target—closing most of a small remaining gap looks artificially tiny in raw percent, while a negligible move far from target can look artificially large. Target-relative `gap_closed` stays consistent across metric directions and scales, while the 2-round evidence gate plus 4-round hard cap avoids stopping right after profiling uncovers a real bottleneck without permitting endless tuning.

### Aspect 4: Flexible qualitative and quantitative form

Do not force every `Validation` document into one ratio. A `Validation` document can be purely qualitative, purely quantitative, or a mix, matching what proves the change for the user.

- **Good (purely qualitative UX validation):**
  ```text
  - V1. Trigger missing-token, expired-token, and unreachable-host errors on
    `onebox login`. Confirm each error states what failed and gives one clear
    next action without printing a raw stack trace.
  ```
- **Good (purely quantitative check):**
  ```text
  - V1. Run the migration on a 100k-row fixture database. Row counts and
    SHA-256 table dumps match the reference output with zero schema diff.
  ```
- **Bad:**
  ```text
  - V1. Score each error message clarity on a 1-10 rubric and confirm an average
    rating >= 8.5 while timing message render latency <= 5 ms.
  ```
- **Why:** Fake numbers distort qualitative checks, while vague prose weakens numeric invariants. Pick whichever form proves the point cleanly.

### Aspect 5: `Deferred Risks` (user-chosen coverage boundary)

Record only real compatibility, operational, or environment risks that the user explicitly chose to defer during the discussion. Never invent speculative risk lists on your own, and keep `Non-goals` out of `Deferred Risks`.

- **Good:**
  ```text
  Deferred Risks:
  - Multi-region active-active Redis failover (user deferred to later rollout;
    this run covers single-region Postgres and Redis only).
  - Keys older than 24 hours under heavy clock skew.
  ```
- **Bad:**
  ```text
  Deferred Risks:
  - Missing `GET /v1/jobs` pagination (out of scope for this change).
  - Theoretical performance on ARM64 nodes never discussed with the user.
  ```
- **Why:** `Deferred Risks` give the user an accurate map of what stays unverified. Mixing in `Non-goals` or invented worries blurs that boundary.

---

## Complete examples

These examples show how finished `Spec` and `Validation` documents scale with change size, delta, and risk.
Structure, headings, and length adapt freely to the task: a small change stays brief and omits `Non-goals` when no boundary confusion exists; a focused system feature carries exact workloads and bounds; a large architectural overhaul spans multiple sections and risk-axis suites without ever being compressed to fit one viewport.
Keep session metadata (`Base`, `Validator` model, `Implementer` model) in the `Validator brief`, not inside `Spec` or `Validation`.

### Example Pair 1: Small behavioral change (no `Non-goals` needed)

Complete `Spec`:

```markdown
# Spec: JSON output for `onebox status`

Add a `--json` flag to `onebox status` for scripts that poll node health.

When `--json` is passed, print one JSON object to stdout with keys `node`
(string), `transport` (`"tailscale"` or `"direct"`), and `online` (boolean).
With `--json`, return exit code `0` when the local daemon answers and `2` when
it is stopped, printing `{"online":false}` in the stopped case.

Keep existing plain-text `onebox status` output and exit codes unchanged when
`--json` is omitted.
```

Complete `Validation`:

```markdown
# Validation: JSON output for `onebox status`

Passing these items confirms `--json` is script-safe in both online and stopped
states without changing default `status` behavior.

- V1. With the daemon running, `onebox status --json` exits `0` and parses with
  `jq`, exposing `node`, `transport` (`"tailscale"` or `"direct"`), and
  `online: true`.
- V2. With the daemon stopped, `onebox status --json` exits `2` and prints
  `{"online":false}` on stdout with no stack trace.
- V3. Running `onebox status` without `--json` matches the baseline output and
  exit code in both running and stopped states.
```

### Example Pair 2: Focused system feature (behavior + performance + deferred risks)

Complete `Spec`:

```markdown
# Spec: Direct cold reads for persistent state

## Principle and goal
Cold reads on a newly claimed node must serve directly from object storage with
bounded read amplification, so startup speed does not rely on prior access
history from another node.

## Behavior and constraints
- `onebox state persist` uploads changed blocks and seals a snapshot that any
  other node can claim cold.
- On a `c6i.xlarge` node in the bucket's region, cold import time (measured
  from `onebox state claim` completion through process exit) for a 5-6 GB
  Python ML environment must finish within 5.0 s, even for a package inside
  that environment that never ran on the persisting node.
- Total host network bytes received during that import must stay within 1.5x of
  logical block bytes read by the NBD device (`/sys/block/nbd*/stat` sectors
  read * 512).
- When the exact same import previously ran on the persisting node, the import
  on the claimed node must finish within 2.0 s under the same 1.5x byte bound.
- If object storage becomes unreachable mid-claim, `claim` exits non-zero with
  a clear error and leaves zero stale mounts or NBD devices.

## Non-goals
- Do not modify the legacy `ublk` backend; limit block-layer changes to NBD.
- Do not alter snapshot garbage collection or retention schedules.
```

Complete `Validation`:

```markdown
# Validation: Direct cold reads for persistent state

Passing this validation confirms cold claim and startup work on
staging-equivalent hardware under real user steps, while cross-region latency
and concurrent claims stay explicitly unverified.

## Environment and user flow
Two `c6i.xlarge` Linux nodes (`t1`, `t2`) in the bucket's region:
1. On `t1`, create a `uv` venv with `torch` and `scipy` installed, run
   `uv run python -c "import torch"`, run `onebox state persist`, then
   `onebox state unlink`.
2. On a fresh `t2` for each target import, run `onebox state claim` and measure
   from claim completion through Python process exit.

## Pass/Fail
- V1. File SHA-256 checksums across the claimed tree on `t2` match `t1`.
- V2. Blocking object-store traffic mid-claim exits non-zero with a clear error
  and leaves zero stale mounts or NBD devices.

## Metric targets and stop rule
- V3 (Cold unseen package). On `t2`, run `uv run python -c "import scipy.linalg"`
  (installed on `t1`, never imported on `t1`): finish within 5.0 s with host
  `net_rx_bytes <= 1.5x` NBD logical bytes read (`/sys/block/nbd*/stat` sectors
  read * 512).
- V4 (Repeated package). On a fresh `t2`, run `uv run python -c "import torch"`
  after step 1: finish within 2.0 s under the same 1.5x byte bound.
- Stop rule: Default target-gap stop rule (`gap_closed < 20%` for 2 consecutive
  rounds without new verifiable profiling evidence, or 4 consecutive rounds
  max), or immediate escalation if profiling proves an object-storage latency
  wall.

## Deferred Risks
- Cross-region S3 latency (same-region bucket only in this run).
- Concurrent `claim` from two nodes against one snapshot.
```

### Example 3: Scaling to a large architectural overhaul

Do not treat Example Pair 2 (about 25 lines, 4 items) as a ceiling when replacing an architecture across multiple components (such as a full storage, caching, and sync overhaul across control plane, cache tier, and local block engine):

- **`Spec` structure (typically 5-8 focused sections, 150-300 lines when warranted):**
  - Open with structural replacement intent (explicitly naming replaced legacy structures to remove, without dictating internal module or struct layout).
  - Lock each subsystem's contracts where guessing causes failures: data model and precedence rules (e.g., explicit `zero` override beating base image), multi-step upload/merge protocols with lock-free DB invariants, CAS compaction-rebase vs lease-fencing (`409`), idempotency and orphan GC, full CLI lifecycle semantics (including pending flush on shutdown and online resize), crash-replay mechanics, and concrete numeric/resource bounds.
- **`Validation` structure (typically 5-7 subsystem suites, 15-35 independent `Vn.m` cases when warranted):**
  - Start with exact lab topology, isolation rules (what live infrastructure must never be touched), cold-cache reset steps, and mandatory teardown.
  - Group suites by subsystem and expand each high-risk area across its relevant risk axes—for example: real mixed file trees (20k+ small files, SQLite `fsync`, symlinks/hardlinks, base-image deletes), live DB lock inspection (`pg_stat_activity`), compaction racing simultaneous reads and writes, multi-step overwrite/delete chains under throttled uploads, `kill -9` mid-operation recovery, constrained-VM OOM/RSS/FD bounds, sustained churn leak checks, membership scaling/failover, and real application cold-start plus wire amplification benchmarks with a clear stop rule.
- **Presentation:** Keep the full Markdown document canonical (save locally and share its path when long) and render it verbatim when displaying inline HTML—never trim contracts or fold suites into a single-screen summary table.
