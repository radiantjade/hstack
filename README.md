# hstack

`hstack` gives agent skills for spec-driven implementation, release clearance, and live status.

## Skills

Three skills cover spec-driven implementations, release clearance, and live status:

| Skill | Cadence | Sessions | Summary |
|---|---|---|---|
| `siv` | Per change (parallel) | `Author` (active session), `Validator`, `Implementer` | Refine `Spec` and `Validation` with the user, implement from `Spec` alone (keeping `Validation` hidden from `Implementer`), validate independently, and record concrete gaps locally in `.siv/deferred-risks.md` |
| `ship` | Per **Exposure** level (`staging`, `beta`, `release`, or `prod`) | `Ship`, `Fix` (on failure) | Read open Issues and commits since the previous `ship`, close `Obsolete` and `Covered` items, run required checks, start `Fix` sessions on failure, and record a clean checkpoint |
| `session-status` | On demand | Active session | Read live thread, Git, and cloud ledger data in parallel, render one inline HTML status sheet, and list verbatim thread links below it |

`siv` stores concise local gaps in gitignored `.siv/deferred-risks.md`.
All workflows confirm model choices interactively at the start of each run.

## Layout

```text
skills/<name>/SKILL.md    one self-contained folder per skill
shared/workflow/          shared routing and execution guides for ship
tools/sync-shared.sh      copies shared/workflow/ into skills/ship/; --check verifies
```

Edit shared files under `shared/workflow/`, then run `tools/sync-shared.sh`.

## Install

Link each skill folder (not `SKILL.md`) into your agent skills directory:

```bash
for s in siv ship session-status; do
  ln -s "$PWD/skills/$s" ~/.claude/skills/$s          # Claude Code
  ln -s "$PWD/skills/$s" ~/.codex/skills/$s           # Codex
  ln -s "$PWD/skills/$s" ~/.gemini/config/skills/$s   # Antigravity
done
```
