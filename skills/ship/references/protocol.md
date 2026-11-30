# Ship protocol

Templates for `ship` triage, `Fix` sessions, and completion reports.

## Triage table

Present this summary to the user in Step 2 before running heavy verification:

```markdown
# Ship triage — <exposure> (`<branch>` @ `<short-sha>`)

Since last ship: `<last-ship-ref>` (`<N>` commits)

## 1. Verify now (required for `<exposure>`)
- **V1** (`#<issue>` / standing suite): <what is checked> — `<command / environment>`
- **V2** (`#<issue>`): <what is checked> — `<command / environment>`

## 2. Close as Obsolete (code gone/replaced)
- `#<issue>` — <1-line reason + commit>

## 3. Close as Covered (already proven on current code)
- `#<issue>` — <1-line reason + commit/test>

## 4. Defer (keep open for higher Exposure)
- `#<issue>` — <1-line reason, e.g. needed for prod, not staging>
```

## Fix brief

Send this brief when spawning a `Fix` session from `Ship`:

```markdown
Role: Fix (skill: ship)
Ship session: <Ship session/thread ID>
Worktree: <worktree path> on branch <fix-branch> (from <target-sha>)

## Failed check(s)
- **V<n>** (`#<issue>`): `<command>`
  - Expected: <pass condition>
  - Observed: <raw failure excerpt + log path>

## Scope
Fix the root cause of the failed check(s) without weakening the check or breaking
adjacent In-Contract guarantees. Re-run the failed check(s) and directly
impacted checks on the final commit, then return the commit SHA, diff summary,
and raw pass evidence to the Ship session.

If the failure proves structurally impossible or requires changing user-facing
behavior, stop and send the evidence to the Ship session.
```

## Ship report

Deliver this concise report to the user in Step 5:

```markdown
# Ship ready — <exposure>

- **Verified commit:** `<sha>` (`<branch>`)
- **Checkpoint:** `<tag or PR/release note>`
- **Verified & passed:** `V1` (`#<issue>`), `V2` (standing suite) — <raw log links>
- **Fixes applied:** `<fix-sha>` (<1-line summary>), or `none`
- **Issues closed:** Verified (`#..`), Obsolete (`#..`), Covered (`#..`)
- **Still deferred:** `#..` (for higher Exposure)
```
