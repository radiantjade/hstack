# T3 Code execution

Use this guide when you run inside a T3 Code thread.
T3 Code hosts persistent top-level threads (`Audit`, `Deliver`, `Ship`, and `Fix`).
Each thread keeps its own provider, model, and workspace setup.

## Start a persistent session

1. Call `orchestrator_capabilities` once if needed to list available providers, models, and option keys (`reasoningEffort`, `serviceTier`).
2. For Codex models, pass `serviceTier: "priority"` (`fast`) unless the user explicitly requests another tier.
3. Call `t3_thread_launch` to create a top-level thread:
   - For an `Audit` or `Ship` session (read-only product code), set `workspaceStrategy: { "type": "root" }` or omit `workspaceStrategy`.
   - For a `Deliver` or `Fix` session (isolated code edits), bind an isolated worktree before the agent starts:

     ```json
     {
       "type": "worktree",
       "baseRef": "<approved base ref>",
       "startFromOrigin": false
     }
     ```

   - Use `startFromOrigin: true` with `origin/<default>` for independent work on a remote default branch. Use `startFromOrigin: false` with the local base when you build on local commits.
4. Put the origin `threadId`, role (`Audit`, `Deliver`, `Ship`, or `Fix`), and brief in `message`.
5. Keep the returned `threadId` and `link`. Refer to threads in user replies with their exact `link`.

## Exchange messages

- Send briefs, check submissions, audit verdicts (`FREEZE` or `REVISE`), escalations, and final reports with `t3_thread_send` (`mode: "queue"`).
- Give each distinct message a unique `clientRequestId`. Reuse the same key only when you retry a failed send.
- Reuse the same `Audit` and `Deliver` `threadId` values throughout the run so context stays continuous.
- When `Audit` finishes Step 5 (or escalates an `Impossible` item), send the report back to the origin `threadId` with `t3_thread_send` (`mode: "queue"`).
- Call `t3_thread_read` only to check delivery or examine an interrupted run. Do not poll in a loop.
- Answer any T3 authorization prompt in the thread that raises it.
- In Step 1 of `contract-deliver`, preview the monochrome 4-section HTML sheet with `html_preview` (dark and light) and show it inline with `html_render` before asking for `fire`.

## Parallel worker sub-sessions (inside `Deliver`)

When `Deliver` starts parallel workers in Step 2, keep them as child subagents of `Deliver`.
Do not start top-level threads for internal workers.

- Use the native subagent tool of the harness when the worker uses the same provider and model as `Deliver`.
- Use `delegate_task` (`mode: "async"`) when you change provider, model, or options, or when you request `isolation: "worktree"`.
- With `isolation: "shared"`, put disjoint owned paths in each worker brief and keep final builds and commits in `Deliver`.
- With `isolation: "worktree"`, merge each worker branch back into the `Deliver` worktree.
