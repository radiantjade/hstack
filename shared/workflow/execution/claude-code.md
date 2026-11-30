# Claude Code execution

Use the assigned model, effort, and checkout from
[model-routing.md](../model-routing.md).

## CLI

Launch a persistent interactive background session from the target checkout or
worktree:

```bash
claude --bg --name "$name" --model "$model" --effort "$effort" \
  --permission-mode "$permission_mode" "$brief"
```

Keep the returned session ID (`claude attach <id>` opens it for the user).
Exchange messages through the native session messaging tools; if an idle session
stopped, run `claude respawn <id>` and retry.

For a headless turn (`Fix` or cross-harness invocation), generate and record a
UUID beforehand so it can always be resumed:

```bash
session_id="$(uuidgen | tr 'A-Z' 'a-z')"
claude -p --session-id "$session_id" --model "$model" --effort "$effort" "$prompt"
```

**Resume an interrupted turn:**

```bash
claude -p --resume "$session_id" --model "$model" --effort "$effort" "$resume_prompt"
```

## Desktop GUI

1. Tell the user the assigned model, effort, worktree, and permission mode, then
   call `start_session` with `initiation: "offer"` and the session title.
2. Once accepted, send the brief via `start_session` using the returned
   `proposal_id`, `prompt`, and `background`.
3. Verify `message.model` and `effort` on the first assistant record before
   continuing. Exchange subsequent messages via the native session tools.
