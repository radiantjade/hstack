# Claude Code execution

Use the assigned model, effort, and checkout from [`model-routing.md`](../model-routing.md).

## CLI

Start a persistent interactive background session from the target checkout or worktree using the role prefix in `--name` (`Ship: <short title>` or `Fix: <short title>`):

```bash
claude --bg --name "$name" --model "$model" --effort "$effort" \
  --permission-mode "$permission_mode" "$brief"
```

Keep the returned session ID (`claude attach <id>` opens the session for the user).
Send messages through the native session tools.
If an idle session stops, run `claude respawn <id>` and send the message again.

For a headless turn (`Fix` or a cross-harness call), generate and record a UUID first so the session can always resume:

```bash
session_id="$(uuidgen | tr 'A-Z' 'a-z')"
claude -p --session-id "$session_id" --model "$model" --effort "$effort" "$prompt"
```

To resume an interrupted turn, pass `--resume`:

```bash
claude -p --resume "$session_id" --model "$model" --effort "$effort" "$resume_prompt"
```

## Desktop GUI

1. Tell the user the assigned model, effort, worktree, and permission mode.
2. Call `start_session` with `initiation: "offer"` and the session title.
3. After the user accepts, send the brief with `start_session` and the returned `proposal_id`, `prompt`, and `background`.
4. Confirm `message.model` and `effort` on the first assistant record before you proceed.
5. Send later messages through the native session tools.
