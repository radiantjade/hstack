# Model routing

`eval-climb` uses two background model slots: `Worker` and `Refactor`.
Ask only for unspecified slots.

| Role | Default effort | Responsibility |
|---|---|---|
| **`Worker`** | `high` or `xhigh` | Implement one assigned candidate in an isolated worktree, commit, run local checks and one `eval`, report results |
| **`Refactor`** | `high` | Remove defects, duplication, unintended inefficiency, and tangled code from `eval/base` without regressing `Primary Score` |

## Select at start

Do not create, read, or save `models.md` or any model config file on disk.
Ask once per unspecified role at the start of a run:

1. If the user named a model and effort for a role, use that choice directly.
2. For each unspecified role (`Worker`, `Refactor`), ask once with the host question tool (or plain-text choices if absent).
3. List the current thread provider first in T3 Code, then other available providers from `orchestrator_capabilities`.

## Recommended defaults

| Harness | `Worker` (`high` / `xhigh`) | `Refactor` (`high`) |
|---|---|---|
| Antigravity (`agy`) | Gemini 4 Neon (`gemini-4-neon`) · `high` | Gemini 4 Neon (`gemini-4-neon`) · `high` |
| Codex | GPT-6.3 Astra (`gpt-6.3-astra`) · `high` · `fast` tier | GPT-6.3 Astra (`gpt-6.3-astra`) · `high` · `fast` tier |
| Claude Code | Claude Opus 5.5 (`claude-opus-5-5`) · `high` | Claude Opus 5.5 (`claude-opus-5-5`) · `high` |

## Execution guides

Read the guide that matches the active session host and provider:

| Host or provider | Guide |
|---|---|
| T3 Code (any base provider) | [t3-code.md](execution/t3-code.md) |
| Antigravity (CLI and App) | [antigravity.md](execution/antigravity.md) |
| Claude Code (CLI and Desktop) | [claude-code.md](execution/claude-code.md) |
| Codex (CLI and Desktop) | [codex.md](execution/codex.md) |
