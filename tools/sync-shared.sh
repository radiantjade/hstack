#!/bin/bash
# Copies shared workflow references from shared/workflow/ into each skill so
# every skill folder is self-contained. With --check, fails on any mismatch.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
check=0
[ "${1:-}" = "--check" ] && check=1

copy() {
  local src="$root/shared/workflow/$1" dst="$root/skills/$2/references/$1"
  if [ "$check" = 1 ]; then
    cmp -s "$src" "$dst" || { echo "differs: skills/$2/references/$1" >&2; exit 1; }
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
  fi
}

for skill in contract-deliver ship; do
  copy model-routing.md "$skill"
  copy execution/t3-code.md "$skill"
  copy execution/antigravity.md "$skill"
  copy execution/claude-code.md "$skill"
  copy execution/codex.md "$skill"
done

[ "$check" = 1 ] && echo "shared files match" || echo "shared files copied"
