# Model routing

Keep model assignments in `shared/workflow/model-routing.md`.
Keep harness start details in `shared/workflow/execution/`.
After you edit files under `shared/workflow/`, run `tools/sync-shared.sh`.

## Model slots per skill

Each skill uses two model slots.
Show and ask **only the two roles of the active skill**.
Do not mention `Ship` or `Fix` inside `contract-deliver`.
Do not mention `Audit` or `Deliver` inside `ship`.

| Skill | Reviewer or coordinator (`xhigh`) | Executor (`high` or `medium`) |
|---|---|---|
| `contract-deliver` | **`Audit`** — start and track `Deliver`, audit and freeze checks, accept delivery, file Issues | **`Deliver`** (+ parallel `Deliver` workers) — plan execution, write code, run frozen checks |
| `ship` | **`Ship`** — triage open Issues for Exposure, run checks | **`Fix`** — repair failed Ship checks |

Different model families in the two slots give cross-model independence for audits.
One model family in both slots keeps execution uniform and fast.
When both slots use one family, do not claim cross-model diversity.

## Select at start

Do **not** create, read, or save `models.md` or any model config file on disk.
Ask cleanly on **every run** for any active role that the user did not name in the prompt:

1. If the user named a model and effort for a role in the prompt, use that choice directly.
2. For each unspecified active role (`Audit` and `Deliver` in `contract-deliver`, or `Ship` and `Fix` in `ship`), ask once with the host question tool (such as `ask_question`). Use plain-text choices only when the host has no question dialog.
3. Ask one short question per unspecified active role and put the recommended choice first:
   - In T3 Code, list the provider of the current thread first, then other available providers from `orchestrator_capabilities`.
   - In a native harness, list the recommended choice of that harness first, then other supported models or tiers.
4. If the user types an untested custom model or effort, do a one-line smoke test first. Use its execution guide.

## Recommended defaults

Match the host harness for the primary recommendation.
In T3 Code, recommend the configured provider of the current thread first (T3 Code also supports cross-provider threads).

| Harness | `Audit` or `Ship` (`xhigh`) | `Deliver` or `Fix` (`high` or `medium`) |
|---|---|---|
| Antigravity (`agy`) | Gemini 4 Neon (`gemini-4-neon`) · `xhigh` | Gemini 4 Neon (`gemini-4-neon`) · `high` |
| Codex | GPT-6.2 Sol (`gpt-6.2-sol`) · `xhigh` · `fast` tier | GPT-6.2 Sol (`gpt-6.2-sol`) · `high` · `fast` tier |
| Claude Code | Claude Opus 5.5 (`claude-opus-5-5`) · `xhigh` | Claude Opus 5.5 (`claude-opus-5-5`) · `medium` |

For Codex, use the `fast` tier (`serviceTier: "priority"` in T3 Code, or `-c 'service_tier="fast"'` in Codex CLI).
Use `ultrafast` only when the user explicitly requests `ultrafast`.

## Persistent sessions and continuity

- Keep `Audit` and `Deliver` as **two persistent interactive sessions** for the full post-fire `contract-deliver` run. Reuse both session IDs so `Audit` remembers every check decision.
- Keep `Ship` as **one persistent interactive session** for one Exposure check. Start each `Fix` session in a clean session and worktree for the failed checks.
- If a selected model, effort, or isolation mode is unavailable, stop and report the error. Do not substitute another option silently.

### Resume an interrupted session

When a session stops mid-turn (because of a lost connection, server restart, killed process, or timeout):

1. Examine the work tree, logs, and any active remote command before you act.
2. Resume that exact session ID per its execution guide with a short status message. Do not start a duplicate owner.
3. Start a replacement session only when the old session cannot resume, and pass what step 1 found.

## Execution guides

Read the guide that matches the active session host and provider:

| Host or provider | Guide |
|---|---|
| T3 Code (any base provider) | [t3-code.md](execution/t3-code.md) |
| Antigravity (CLI and App) | [antigravity.md](execution/antigravity.md) |
| Claude Code (CLI and Desktop) | [claude-code.md](execution/claude-code.md) |
| Codex (CLI and Desktop) | [codex.md](execution/codex.md) |
