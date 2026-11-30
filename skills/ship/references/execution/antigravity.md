# Antigravity execution

Use the assigned model, effort, and checkout from
[model-routing.md](../model-routing.md).

## Quota rule (1x default agent)

Keep every session on the **default agent**: omit `--agent`, never wrap workflow
roles in custom agents (`.agents/agents/*`, plugin agents, or `define_subagent`),
and run the invoking session on the default agent so `TypeName: "self"` inherits
it. On consumer subscriptions (`agy` 1.5.17+), custom agents draw Gemini quota at
4x; the default agent, built-in subagents, and skills stay at 1x.

## Native persistent session (App and CLI)

Launch a persistent session with `invoke_subagent`:

- **`Contract` or `Ship` session** (`Workspace: "inherit"`):

  ```json
  {
    "TypeName": "self",
    "Role": "Contract: <slug>",
    "Workspace": "inherit",
    "Model": "inherit",
    "Prompt": "<Contract or Ship brief>"
  }
  ```

- **`Deliver` or `Fix` session** (`Workspace: "branch"` for an isolated worktree):

  ```json
  {
    "TypeName": "self",
    "Role": "Deliver: <slug>",
    "Workspace": "branch",
    "Model": "inherit",
    "Prompt": "<Deliver or Fix brief>"
  }
  ```

Keep the returned `conversationId` and exchange messages with `send_message`:

```json
{"Recipient": "<other conversationId>", "Message": "<message>"}
```

An idle child wakes on the next message and preserves its context. Keep the child
alive until the run completes, and record its branch and commit before cleanup.

When `Deliver` spawns parallel workers in Step 2, keep `TypeName: "self"` (1x
default agent) with `Workspace: "inherit"` (strict disjoint owned paths inside
`Deliver`'s worktree, no commits by workers) or `Workspace: "branch"` (merged
back by `Deliver`).

## Headless CLI (`agy -p`)

When launching a non-interactive Antigravity turn from another harness:

```bash
agy --sandbox --mode accept-edits --model gemini-4-neon --effort high \
  --output-format json -p "$prompt"
```

For read-only `Contract` / `Ship` turns, use `--mode plan` and
`--settings '{"permissions":{"deny":["write_file(*)"]}}'`. Record
`conversation_id` from the JSON output (or first `stream-json` `init` event).

**Resume an interrupted turn:**

```bash
agy --sandbox --mode accept-edits --model gemini-4-neon --effort high \
  --conversation "$conversation_id" --output-format json -p "$resume_prompt"
```
