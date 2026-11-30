# Ship protocol

This file gives the templates for `ship` triage, `Fix` sessions, and completion reports.

## Triage table

Present this summary to the user in Step 2 before you run heavy checks:

```markdown
# Ship triage — <exposure> (`<branch>` @ `<short-sha>`)

Since last ship: `<last-ship-ref>` (`<N>` commits)

## 1. Verify now (required for `<exposure>`)
- **V1** (`#<issue>` / required suite): <what is checked> — `<command / environment>`
- **V2** (`#<issue>`): <what is checked> — `<command / environment>`

## 2. Close as Obsolete (code gone or replaced)
- `#<issue>` — <1-line reason + commit>

## 3. Close as Covered (already proved on current code)
- `#<issue>` — <1-line reason + commit/test>

## 4. Defer (keep open for higher Exposure)
- `#<issue>` — <1-line reason, e.g. needed for prod, not staging>
```

## Fix brief

Send this brief when `Ship` starts a `Fix` session:

```markdown
Role: Fix (skill: ship)
Ship session: <Ship session/thread ID>
Worktree: <worktree path> on branch <fix-branch> (from <target-sha>)

## Failed checks
- **V<n>** (`#<issue>`): `<command>`
  - Expected: <pass rule>
  - Observed: <raw failure excerpt + log path>

## Scope
Repair the root cause of the failed checks. Do not weaken the checks. Do not break adjacent In-Contract guarantees. Run the failed checks and directly affected checks on the final commit. Return the commit SHA, diff summary, and raw pass evidence to Ship.

If the repair proves structurally impossible or requires a change to user-facing behavior, stop and send raw evidence to Ship.
```

## Ship report

Send this concise report to the user in Step 5:

```markdown
# Ship ready — <exposure>

- **Verified commit:** `<sha>` (`<branch>`)
- **Checkpoint:** `<tag or PR/release note>`
- **Verified and passed:** `V1` (`#<issue>`), `V2` (required suite) — <raw log links>
- **Fixes applied:** `<fix-sha>` (<1-line summary>), or `none`
- **Issues closed:** Verified (`#..`), Obsolete (`#..`), Covered (`#..`)
- **Still deferred:** `#..` (for higher Exposure)
```
