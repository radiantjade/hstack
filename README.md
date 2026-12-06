# hstack

`hstack` gives agent skills built on one principle.
Full correctness of a feature is probabilistic, and the delivery loop is deterministic.

## Skills

Three skills cover delivery, release clearance, and live status:

| Skill | Cadence | Sessions | Summary |
|---|---|---|---|
| `contract-deliver` | Per change (parallel) | Active session (Step 1), `Audit`, `Deliver` (+ optional parallel workers) | Lock a 1-page **Contract** (*what* and *what coverage*) in the active discussion, hand off after `fire` to `Audit` and `Deliver`, audit and freeze checks before execution, deliver deterministically, file concrete **Out-of-Contract** gaps as Issues, and report the final result back to the origin session |
| `ship` | Per **Exposure** level (`staging`, `beta`, `release`, or `prod`) | `Ship`, `Fix` (on failure) | Read open Issues and commits since the previous `ship`, close `Obsolete` and `Covered` items, run required checks, start `Fix` sessions on failure, and record a clean checkpoint |
| `session-status` | On demand | Active session | Read live thread, Git, and cloud ledger data in parallel, render one inline HTML status sheet, and list verbatim thread links below it |

This workflow uses no `.pgv/`, `.contracts/`, or `models.md` files anywhere.
Guaranteed results stay in commit or PR history.
Unverified product gaps stay in the project issue tracker.
The workflow confirms model choices interactively at the start of each run.

## Layout

```text
skills/<name>/SKILL.md    one self-contained folder per skill
shared/workflow/          source of truth for shared routing and execution guides
tools/sync-shared.sh      copies shared/workflow/ into each skill; --check verifies
```

Edit shared files under `shared/workflow/`, then run `tools/sync-shared.sh`.

## Install

Link each skill folder (not `SKILL.md`) into your agent skills directory:

```bash
for s in contract-deliver ship session-status; do
  ln -s "$PWD/skills/$s" ~/.claude/skills/$s     # Claude Code
  ln -s "$PWD/skills/$s" ~/.codex/skills/$s      # Codex
done
```
