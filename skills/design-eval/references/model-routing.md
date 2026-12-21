# Model routing

`design-eval` uses two optional background model slots: `Auditor` and `Builder`.
Ask only for unspecified slots.

| Role | Default effort | Responsibility |
|---|---|---|
| **`Auditor`** | `xhigh` | Read the real codebase against `eval_spec.md`, report P0-P2 blind spots and gaming paths |
| **`Builder`** | `high` | Implement immutable `Eval Command`, fixtures, and resets, run calibration and mandatory checks |

Different model families between `Author` and `Auditor` give cross-model independence for the codebase audit.

## Select at start

Do not create, read, or save `models.md` or any model config file on disk.
Ask once per unspecified active role at the start of a run:

1. If the user named a model and effort for a role, use that choice directly.
2. For each unspecified active role, ask once with the host question tool (or plain-text choices if absent).
3. List the current thread provider first in T3 Code, then other available providers from `orchestrator_capabilities`.

## Recommended defaults

| Harness | `Auditor` (`xhigh`) | `Builder` (`high`) |
|---|---|---|
| Antigravity (`agy`) | Gemini 4 Neon (`gemini-4-neon`) · `xhigh` | Gemini 4 Neon (`gemini-4-neon`) · `high` |
| Codex | GPT-6.3 Astra (`gpt-6.3-astra`) · `xhigh` · `fast` tier | GPT-6.3 Astra (`gpt-6.3-astra`) · `high` · `fast` tier |
| Claude Code | Claude Mythos 5.2 (`claude-mythos-5-2`) · `xhigh` | Claude Opus 5.5 (`claude-opus-5-5`) · `high` |

## Execution guides

Read the guide that matches the active session host and provider:

| Host or provider | Guide |
|---|---|
| T3 Code (any base provider) | [t3-code.md](execution/t3-code.md) |
| Antigravity (CLI and App) | [antigravity.md](execution/antigravity.md) |
| Claude Code (CLI and Desktop) | [claude-code.md](execution/claude-code.md) |
| Codex (CLI and Desktop) | [codex.md](execution/codex.md) |
