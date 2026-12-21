# T3 Code execution

Use this guide when you run inside a T3 Code thread.
T3 Code hosts persistent top-level threads (`Validator` and `Implementer`).
Each thread keeps its own provider, model, and workspace setup.

## Start a persistent session

1. Call `orchestrator_capabilities` once if needed to list available providers, models, and option keys (`reasoningEffort`, `serviceTier`).
2. For Codex models, pass `serviceTier: "priority"` (`fast`) unless the user explicitly requests another tier.
3. Call `t3_thread_launch` to create a top-level thread with the role prefix in `title` (`Validator: <short title>`, `Implementer: <short title>`):
   - For a `Validator` session, start it from the repository root (`workspaceStrategy: { "type": "root" }` or omitted) to coordinate `Implementer` and update `.siv/deferred-risks.md`. Execute validation builds in a separate detached checkout per `SKILL.md` Phase 3.
   - For an `Implementer` session (isolated code edits), bind an isolated worktree before the agent starts:

     ```json
     {
       "type": "worktree",
       "baseRef": "<approved base ref>",
       "startFromOrigin": false
     }
     ```

   - Use `startFromOrigin: true` with `origin/<default>` for independent work on a remote default branch. Use `startFromOrigin: false` with the local base when you build on local commits.
4. Put the `Author` (or `Validator`) `threadId`, role, and brief in `message`. When launching `Validator` and `t3_thread_group` is available, also include the T3 thread group (`id` and `name`) from [Thread groups](#thread-groups) so `Validator` can add `Implementer` to the same group.
5. Keep the returned `threadId` and `link`. Refer to threads in user replies with their exact `link`.
6. Put `Author` and every spawned session for the run into one T3 thread group per [Thread groups](#thread-groups).

## Thread groups

Keep `Author`, `Validator`, and `Implementer` in one T3 thread group using `t3_thread_group` (look it up with `tool_search` and call it via `tool_call`).
If `t3_thread_group` is unavailable in the host T3 Code build, skip grouping without blocking the run.

1. Resolve the group when the first spawned session (`Validator`, `Implementer`, or both together) is created:
   - Check whether `Author` already belongs to a group (`t3_thread_list`). If `Author` already has a group, reuse its `{ id, name }`.
   - Otherwise, generate a new UUID for `id` and choose a concise `name` that fits the `siv` task (for example, the task's `<short title>`).
2. Right after `t3_thread_launch` returns, call `t3_thread_group` with `action: "group"` and `group: { "id": "<uuid>", "name": "<name>" }`:
   - Add `Author` (omit `threadId` when calling from `Author`, unless `Author` is already in that group).
   - Add each newly spawned thread (`threadId: "<spawned threadId>"`).
3. When a subsequent session (`Implementer`, or a replacement session) is launched later in the same run, add its `threadId` to that exact `{ id, name }` with `t3_thread_group` (`action: "group"`):
   - `Validator` reads `{ id, name }` from the launch message (or from its own entry in `t3_thread_list` if omitted) and calls `t3_thread_group` for `Implementer` right after launching `Implementer`. Keep `Implementer`'s brief `Spec`-only.

## Exchange messages

- Send briefs, `Implementation ready` messages, `Validation feedback`, escalations, resume messages, and final reports with `t3_thread_send` (`mode: "queue"`).
- Give each distinct message a unique `clientRequestId`. Reuse the same key only when you retry a failed send.
- Reuse the same `Validator` and `Implementer` `threadId` values throughout the run (including after escalation) so context stays continuous.
- When `Validator` completes Phase 4 (or escalates), send the report back to `Author`'s `threadId` with `t3_thread_send` (`mode: "queue"`).
- Call `t3_thread_read` only to inspect delivery or examine an interrupted run. Do not poll in a loop.
- Answer any T3 authorization prompt in the thread that raises it.
- In Phase 1, keep complete Markdown as the canonical `Spec` and `Validation` documents. Preview each full document as HTML with `html_preview` (`dark` and `light`) and show it inline with `html_render` before asking for approval:
  - Never summarize, trim contracts, or collapse validation cases into cramped summary tables to fit under `html_render`'s `height` parameter (`2000` px).
  - Pass `height: min(contentHeight, 2000)` to `html_render` (the frame fits taller documents up to `20000` px and scrolls cleanly).
  - For long multi-section documents, also save the canonical Markdown locally (such as in the session scratch directory or another untracked path) and share its clickable path alongside the inline HTML so the user can inspect the full Markdown directly.
