---
name: session-status
description: Show the live status of project threads and workspace resources in an inline HTML sheet. Use when the user asks for the current status of sessions, threads, branches, or running infrastructure.
---

Read live data from tools in parallel. Do not reuse data from an earlier turn.

1. List recent threads with `t3_thread_list`.
2. Read the latest messages of each active or unsettled thread with `t3_thread_read`.
3. Check the Git status, branches, worktrees, and stashes of each repository in the workspace.
4. Refresh the cloud ledger if the workspace has one. Read the updated ledger.
5. Build one HTML sheet with a layout that fits the live data. Include active work, blockers, idle resources, and open decisions.
6. Check the HTML sheet with `html_preview` in dark mode and light mode.
7. Show the HTML sheet with `html_render`.
8. List the verbatim link of each thread from the sheet in the reply. Do not repeat the sheet. State only changes since the previous check or open decisions.
