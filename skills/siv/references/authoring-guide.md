# Authoring Guide (`Author`, `Spec`, and `Validation`)

Writing well does not mean writing long lists of rules.
A bloated rule sheet pushes agents into mechanical box-checking and hides what actually matters.
Strong technical prose is crisp, direct, and proportional to the task. A small change can be a few sharp lines. A complex system change can carry exact commands, numbers, and tradeoffs.

This guide shows good and bad practice by aspect across three parts: how `Author` converses with the user, how `Author` writes `Spec` for `Implementer`, and how `Author` writes `Validation` for `Validator`.
Two complete finished sheet pairs appear at the end.

---

## Part 1: Conversing with the User (`Author`'s rhythm)

`Author` works like a researcher drafting a technical paper with an advisor.
`Author` inspects the codebase, proposes sensible depth and wording, and lets the user adjust what matters.
Bring up work maturity only when it is unclear from the conversation and changes how deep `Validation` needs to go.

### Aspect 1: Pacing with grounded proposals

Discuss one focused point at a time and orient lightly on where it sits in the whole flow. Share one grounded recommendation from the codebase and ask what the user thinks. Wait for the user's cue before moving on or drafting the final sheet.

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

### Aspect 5: Depth and form matched to user priorities

Let the user's emphasis and adjustments set depth. Give exact commands, formats, and edge behavior where the user cares deeply, and stay brief where behavior is clear.

- **Good:** A brief prose `Spec` for a small CLI flag, or a structured `Spec` with exact output blocks and numeric limits for a critical production storage change.
- **Bad:** Expanding a minor tweak into a uniform multi-page document with empty sections and redundant summaries.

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

### Aspect 2: Pass/Fail items vs Metric targets

Separate clear Pass/Fail behavior checks from continuous Metric targets (latency, throughput, or resource budgets) that need a concrete baseline and stop rules. Include Metric targets only when the change actually involves continuous metrics.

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
  - Stop rule: Stop and escalate raw query profiles if two consecutive rounds
    improve p95 by less than 10% or hit disk IOPS saturation.
  ```
- **Bad:**
  ```text
  - V1. Search feels fast on large datasets.
  ```
- **Why:** Behavioral changes stay clean without invented benchmarks. Performance changes stay grounded with exact workloads, real baselines, and stop rules that prevent endless tuning.

### Aspect 3: Flexible qualitative and quantitative form

Do not force every `Validation` sheet into one ratio. A `Validation` sheet can be purely qualitative, purely quantitative, or a mix, matching what proves the change for the user.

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

### Aspect 4: `Deferred Risks` (user-chosen coverage boundary)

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

## Complete sheet examples

These two complete pairs show how finished sheets look in practice.
Structure, headings, and length adapt freely to the task. A small change stays brief and omits `Non-goals` when no boundary confusion exists. A deep system change carries exact workloads and bounds.
Keep session metadata (`Base`, `Validator` model, `Implementer` model) in the `Validator brief`, not inside `Spec` or `Validation`.

### Example Pair 1: Small behavioral change (no `Non-goals` needed)

Complete `Spec` sheet:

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

Complete `Validation` sheet:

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

### Example Pair 2: Deep system change (behavior + performance + deferred risks)

Complete `Spec` sheet:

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

Complete `Validation` sheet:

```markdown
# Validation: Direct cold reads for persistent state

Passing this sheet confirms cold claim and startup work on staging-equivalent
hardware under real user steps, while cross-region latency and concurrent
claims stay explicitly unverified.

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
- Stop rule: Stop and escalate raw measurements and bottleneck diagnosis if two
  consecutive rounds improve V3 by less than 10% or hit an S3 latency wall.

## Deferred Risks
- Cross-region S3 latency (same-region bucket only in this run).
- Concurrent `claim` from two nodes against one snapshot.
```
