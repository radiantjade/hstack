# Codex execution

Use the assigned model, effort, and checkout from [`model-routing.md`](../model-routing.md).

Always pass `-c 'service_tier="fast"'` (or T3 Code `serviceTier: "priority"`) unless the user explicitly requests `ultrafast` or another tier.
This flag prevents local `~/.codex/config.toml` defaults from silent `ultrafast` quota use.

## CLI

For a persistent interactive session, use the native thread launcher of the host with the role prefix (`Validator: <short title>`, `Implementer: <short title>`).
Start `Implementer` inside its isolated worktree.
`Validator` executes validation builds in a separate detached checkout per `SKILL.md` Phase 3.

Keep both thread IDs.
To send a queued message to an active thread from the shell, run this command:

```bash
codex queue --thread "$thread_id" --resume --message "$text"
```

For a headless cross-harness turn, run `codex exec`:

```bash
codex exec -m "$model" \
  -c "model_reasoning_effort=\"$effort\"" \
  -c 'service_tier="fast"' \
  "$prompt"
```

Record `thread_id` from the first `--json` `thread.started` event.

To resume an interrupted turn, run `codex exec resume`:

```bash
codex exec resume -m "$model" \
  -c "model_reasoning_effort=\"$effort\"" \
  -c 'service_tier="fast"' \
  "$session_id" "$resume_prompt"
```

## Desktop GUI

Create a thread with the assigned model, effort, and service tier (`create_thread`).
Keep the thread ID and send messages with `send_message_to_thread`.
Use a Codex desktop thread whenever validation requires Browser Use or Computer Use.
