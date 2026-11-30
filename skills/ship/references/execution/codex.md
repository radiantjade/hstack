# Codex execution

Use the assigned model, effort, and checkout from
[model-routing.md](../model-routing.md).

**Service tier:** always pass `-c 'service_tier="fast"'` (or T3 Code
`serviceTier: "priority"`) unless the user explicitly asks for `ultrafast` or
another tier, so local `~/.codex/config.toml` defaults cannot silently burn
`ultrafast` quota.

## CLI

For a persistent interactive session in the target checkout/worktree, use the
host's native thread launcher and keep both thread IDs. To deliver a queued
message to an existing thread from the shell:

```bash
codex queue --thread "$thread_id" --resume --message "$text"
```

For a headless turn (e.g., cross-harness invocation):

```bash
codex exec -m "$model" \
  -c "model_reasoning_effort=\"$effort\"" \
  -c 'service_tier="fast"' \
  "$prompt"
```

Record `thread_id` from the first `--json` `thread.started` event.

**Resume an interrupted turn:**

```bash
codex exec resume -m "$model" \
  -c "model_reasoning_effort=\"$effort\"" \
  -c 'service_tier="fast"' \
  "$session_id" "$resume_prompt"
```

## Desktop GUI

Create a thread in the target checkout/worktree with the assigned model, effort,
and service tier (`create_thread`), keep the thread ID, and exchange messages via
`send_message_to_thread`. Use a Codex desktop thread whenever a check requires
Browser Use or Computer Use.
