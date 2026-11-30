# T3 Code execution

Use this guide when running inside a T3 Code thread. T3 hosts persistent
top-level threads (`Contract`, `Deliver`, `Ship`, `Fix`), each with its own
provider, model, and workspace binding.

## Launch a persistent session

1. Call `orchestrator_capabilities` once if needed to verify available providers,
   models, and option keys (`reasoningEffort`, `serviceTier`, etc.).
   - For Codex models, pass `serviceTier: "priority"` (`fast`) unless the user
     explicitly asks for another tier.
2. Call `t3_thread_launch` to create a top-level thread:
   - **`Contract` or `Ship` session** (reads the repo, does not edit product code):
     bind `workspaceStrategy: { "type": "root" }` (or omit `workspaceStrategy`).
   - **`Deliver` or `Fix` session** (edits code in isolation): bind an isolated
     worktree before the agent starts:

     ```json
     {
       "type": "worktree",
       "baseRef": "<approved base ref>",
       "startFromOrigin": false
     }
     ```

     Use `startFromOrigin: true` with `origin/<default>` for independent work on
     a remote default branch; use `startFromOrigin: false` with the local base
     when building on local commits.
3. Include the launcher's `threadId`, role (`Contract`, `Deliver`, `Ship`, or
   `Fix`), and brief in `message`. Keep the returned `threadId` and `link`.
   Reference threads in user-facing replies using their verbatim `link`.

## Exchange messages

- Send briefs, test submissions, audit verdicts (`FREEZE` / `REVISE`),
  escalations, and final results with `t3_thread_send` (`mode: "queue"`).
- Give each distinct message a unique `clientRequestId` (reuse the same key only
  when retrying a failed send).
- Reuse the same `Contract` and `Deliver` `threadId`s throughout the run so
  context stays continuous.
- Read the other thread with `t3_thread_read` only when verifying delivery or
  inspecting an interrupted run; avoid polling loops.
- Handle any T3 authorization prompt in the thread that raises it.

## Parallel worker sub-sessions (inside `Deliver`)

When `Deliver` fans out parallel workers in Step 2, keep them as child
subagents of `Deliver` rather than launching top-level threads:

- Use the harness's native subagent tool when staying on `Deliver`'s own
  provider/model, or `delegate_task` (`mode: "async"`) when changing provider,
  model, options, or requesting `isolation: "worktree"`.
- With `isolation: "shared"`, enforce disjoint owned paths in each worker brief
  and keep final builds/commits in `Deliver`. With `isolation: "worktree"`,
  merge each worker's branch back into `Deliver`'s worktree.
