# Antigravity execution

Use the assigned model, effort, and checkout from [`model-routing.md`](../model-routing.md).

## Quota rule (1x default agent)

Keep every session on the **default agent**:

- Do not pass `--agent`.
- Do not wrap workflow roles in custom agents (`.agents/agents/*`, plugin agents, or `define_subagent`).
- Run the caller session on the default agent so `TypeName: "self"` inherits the default agent.

On consumer subscriptions (`agy` 1.5.17+), custom agents consume Gemini quota at 4x.
The default agent, built-in subagents, and skills stay at 1x.

## Native persistent session (App and CLI)

Start a persistent session with `invoke_subagent`:

- For a `Ship` session (`Workspace: "inherit"`):

  ```json
  {
    "TypeName": "self",
    "Role": "Ship: <slug>",
    "Workspace": "inherit",
    "Model": "inherit",
    "Prompt": "<Ship brief>"
  }
  ```

- For a `Fix` session (`Workspace: "branch"` for an isolated worktree):

  ```json
  {
    "TypeName": "self",
    "Role": "Fix: <slug>",
    "Workspace": "branch",
    "Model": "inherit",
    "Prompt": "<Fix brief>"
  }
  ```

Keep the returned `conversationId` and send messages with `send_message`:

```json
{"Recipient": "<other conversationId>", "Message": "<message>"}
```

An idle child wakes on the next message and keeps its context.
Keep the child alive until the run ends, and record its branch and commit before cleanup.

## Headless CLI (`agy -p`)

When another harness starts a non-interactive Antigravity turn, run this command:

```bash
agy --sandbox --mode accept-edits --model gemini-4-neon --effort high \
  --output-format json -p "$prompt"
```

For read-only `Ship` turns, pass `--mode plan` and `--settings '{"permissions":{"deny":["write_file(*)"]}}'`.
Record `conversation_id` from the JSON output (or the first `stream-json` `init` event).

To resume an interrupted turn, pass `--conversation`:

```bash
agy --sandbox --mode accept-edits --model gemini-4-neon --effort high \
  --conversation "$conversation_id" --output-format json -p "$resume_prompt"
```
