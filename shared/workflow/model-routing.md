# Model routing

Keep model assignments in `shared/workflow/model-routing.md` and harness launch
details in `shared/workflow/execution/`. Run `tools/sync-shared.sh` after editing.

## Model slots per skill

Each skill uses two model slots—show and ask **only the two roles of the active
skill** (never mention `Ship`/`Fix` inside `contract-deliver`, and never mention
`Contract`/`Deliver` inside `ship`):

| Skill | Reviewer / coordinator (`xhigh`) | Executor (`high` / `medium`) |
|---|---|---|
| `contract-deliver` | **`Contract`** — scoping guarantees, auditing & freezing tests | **`Deliver`** (+ any parallel `Deliver` workers) — planning execution, implementing, running frozen tests |
| `ship` | **`Ship`** — triaging open Issues for Exposure, running checks | **`Fix`** — repairing failed Ship checks |

Assigning different model families to the two slots adds cross-model independence
for audits/verification; assigning the same family keeps execution uniform and
fast. When both slots use one family, do not claim cross-model diversity.

## Confirm at start

Do **not** create, read, or persist a `models.md` (or any saved model config
file) on disk. Ask cleanly on **every invocation** for any active role the user
did not already name in the prompt:

1. If the user explicitly specified a role's model/effort for this run, apply it
   directly without re-asking for that role.
2. For any remaining active role(s) (`Contract` and `Deliver` in
   `contract-deliver`; `Ship` and `Fix` in `ship`), ask once using the host's
   interactive multiple-choice question tool (e.g. `ask_question`; plain-text
   choices only if the host has no question dialog)—one question per unspecified
   active role, recommended choice first:
   - In T3 Code, offer the current thread's provider first alongside other
     available providers from `orchestrator_capabilities`.
   - In a native harness, offer that harness's recommended choice first,
     followed by other supported models/tiers.
3. Before launching an untested custom model or effort that the user typed in,
   smoke-test it once with a one-line prompt per its execution guide.

## Recommended defaults

Match the host harness when recommending the primary slot; in T3 Code, prefer the
current thread's configured provider first (cross-provider threads are supported).

| Harness | `Contract` / `Ship` (`xhigh`) | `Deliver` / `Fix` (`high` / `medium`) |
|---|---|---|
| Antigravity (`agy`) | Gemini 4 Neon (`gemini-4-neon`) · `xhigh` | Gemini 4 Neon (`gemini-4-neon`) · `high` |
| Codex | GPT-6.2 Sol (`gpt-6.2-sol`) · `xhigh` · `fast` tier | GPT-6.2 Sol (`gpt-6.2-sol`) · `high` · `fast` tier |
| Claude Code | Claude Opus 5.5 (`claude-opus-5-5`) · `xhigh` | Claude Opus 5.5 (`claude-opus-5-5`) · `medium` |

**Codex service tier:** use `fast` (`serviceTier: "priority"` in T3 Code;
`-c 'service_tier="fast"'` in Codex CLI). Use `ultrafast` only when the user
explicitly asks for it.

## Persistent sessions and continuity

- `Contract` and `Deliver` are **two persistent interactive sessions** for the
  life of one `contract-deliver` run. Keep both sessions alive and reuse their
  thread/session IDs so `Contract` remembers every audit decision and never
  resets goalposts.
- `Ship` is **one persistent interactive session** for an exposure check. Each
  `Fix` session runs in its own clean session/worktree for the failed check(s).
- If a selected model, effort, or isolation mode is unavailable, stop and report
  instead of silently substituting.

### Resuming an interrupted session

When a session stops mid-turn (lost connection, server restart, killed process,
timeout):

1. Inspect the working tree, logs, and any live remote command before acting.
2. Resume that exact session ID using its execution guide with a short status
   message rather than spawning a duplicate owner.
3. Spawn a replacement only if the session cannot be resumed, passing what step 1
   found.

## Execution guides

Read the guide matching the active session host and provider:

| Host / Provider | Guide |
|---|---|
| T3 Code (any underlying provider) | [t3-code.md](execution/t3-code.md) |
| Antigravity (CLI & App) | [antigravity.md](execution/antigravity.md) |
| Claude Code (CLI & Desktop) | [claude-code.md](execution/claude-code.md) |
| Codex (CLI & Desktop) | [codex.md](execution/codex.md) |
