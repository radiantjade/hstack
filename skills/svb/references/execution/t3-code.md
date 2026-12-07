# T3 Code execution

Use this guide when you run inside a T3 Code thread.
T3 Code hosts persistent top-level threads (`Validator` and `Builder`).
Each thread keeps its own provider, model, and workspace setup.

## Start a persistent session

1. Call `orchestrator_capabilities` once if needed to list available providers, models, and option keys (`reasoningEffort`, `serviceTier`).
2. For Codex models, pass `serviceTier: "priority"` (`fast`) unless the user explicitly requests another tier.
3. Call `t3_thread_launch` to create a top-level thread with the role prefix in `title` (`Validator: <short title>`, `Builder: <short title>`):
   - For a `Validator` session, start it from the repository root (`workspaceStrategy: { "type": "root" }` or omitted) to coordinate `Builder` and update `.svb/deferred-risks.md`. Execute validation builds in a separate detached checkout per `SKILL.md` Phase 3.
   - For a `Builder` session (isolated code edits), bind an isolated worktree before the agent starts:

     ```json
     {
       "type": "worktree",
       "baseRef": "<approved base ref>",
       "startFromOrigin": false
     }
     ```

   - Use `startFromOrigin: true` with `origin/<default>` for independent work on a remote default branch. Use `startFromOrigin: false` with the local base when you build on local commits.
4. Put the `Author` (or `Validator`) `threadId`, role, and brief in `message`.
5. Keep the returned `threadId` and `link`. Refer to threads in user replies with their exact `link`.

## Exchange messages

- Send briefs, `Build ready` messages, `Validation feedback`, escalations, resume messages, and final reports with `t3_thread_send` (`mode: "queue"`).
- Give each distinct message a unique `clientRequestId`. Reuse the same key only when you retry a failed send.
- Reuse the same `Validator` and `Builder` `threadId` values throughout the run (including after escalation) so context stays continuous.
- When `Validator` completes Phase 4 (or escalates), send the report back to `Author`'s `threadId` with `t3_thread_send` (`mode: "queue"`).
- Call `t3_thread_read` only to inspect delivery or examine an interrupted run. Do not poll in a loop.
- Answer any T3 authorization prompt in the thread that raises it.
- In Phase 1, preview the approved `Spec` HTML sheet and `Validation` HTML sheet with `html_preview` (`dark` and `light`) and show each inline with `html_render` before asking for approval.
