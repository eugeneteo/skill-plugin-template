#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

locate_gate() {
  local candidates=()
  if [[ -n "${SKILLS_PLUMBING_DIR:-}" ]]; then
    candidates+=("$SKILLS_PLUMBING_DIR/tools/post_refresh_gate.py")
  fi
  candidates+=(
    "$REPO/../skills-plumbing/tools/post_refresh_gate.py"
    "$HOME/code/skills-plumbing/tools/post_refresh_gate.py"
  )
  for c in "${candidates[@]}"; do
    if [[ -f "$c" ]]; then
      echo "$c"
      return 0
    fi
  done
  return 1
}

if ! GATE="$(locate_gate)"; then
  echo "error: could not locate skills-plumbing/tools/post_refresh_gate.py" >&2
  echo "Set SKILLS_PLUMBING_DIR or place skills-plumbing as a sibling or at ~/code/skills-plumbing." >&2
  exit 1
fi

exec python3 "$GATE" --repo "$REPO" "$@"
