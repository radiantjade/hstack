# hstack

Agent skills built around one principle: **treat a feature's full correctness as
probabilistic, and make the development loop deterministic.**

## Skills

Two skills operating on two separate cadences:

| Skill | Cadence | Sessions | What it does |
|---|---|---|---|
| `contract-deliver` | Per change (parallel) | `Contract` · `Deliver` *(+ optional parallel workers)* | Locks a 1-page **Contract** (*what* + *at what coverage*), lets `Deliver` plan execution and parallelize only disjoint slices, audits and freezes checks before execution, delivers deterministically, and files concrete **Out-of-Contract** gaps as Issues |
| `ship` | Per **Exposure** level (`staging`, `beta`, `release` / `prod`) | `Ship` · `Fix` *(on failure)* | Reads open Issues and commits since the last `ship`, closes `Obsolete` and `Covered` items, runs only remaining required checks, spawns `Fix` sessions for failures, and records a clean checkpoint |

There is no custom `.pgv/`, `.contracts/`, or `models.md` file anywhere.
Guaranteed results live in commit/PR history, intentionally unverified product
gaps live in the project's Issue tracker, and model choices are confirmed
interactively at the start of each run.

## Layout

```text
skills/<name>/SKILL.md    one self-contained folder per skill
shared/workflow/          source of truth for shared routing and execution guides
tools/sync-shared.sh      copies shared/workflow/ into each skill; --check verifies
```

Edit shared files under `shared/workflow/`, then run `tools/sync-shared.sh`.

## Install

Link each skill folder (not `SKILL.md`) into your agent's skills directory:

```bash
for s in contract-deliver ship; do
  ln -s "$PWD/skills/$s" ~/.claude/skills/$s     # Claude Code
  ln -s "$PWD/skills/$s" ~/.codex/skills/$s      # Codex
done
```
