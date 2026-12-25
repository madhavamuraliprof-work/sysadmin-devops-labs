#!/usr/bin/env bash
set -u

# G04 verify script. Drafted with AI help from my checks; tested locally on 2026-12-21.
# I review every line and can explain it before this lab counts as done.
# Usage: ./verify_lab.sh <path-to-practice-repo>
# Prints [PASS]/[FAIL] per objective. Read-only: never changes the repo.

if [ "$#" -ne 1 ]; then
  echo "[FAIL] usage: $0 <path-to-practice-repo>"
  exit 2
fi

REPO="$1"
LAB_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -d "$REPO" ]; then
  echo "[FAIL] repo path does not exist: $REPO"
  exit 2
fi

pass=0
fail=0
check() {
  local name="$1" ok="$2" detail="$3"
  if [ "$ok" = "true" ]; then
    echo "[PASS] $name"; [ -n "$detail" ] && echo "       $detail"; pass=$((pass+1))
  else
    echo "[FAIL] $name"; [ -n "$detail" ] && echo "       $detail"; fail=$((fail+1))
  fi
}

branch="$(git -C "$REPO" branch --show-current 2>/dev/null || true)"
status="$(git -C "$REPO" status --porcelain=v1 2>/dev/null || true)"
note="$REPO/incident-notes.md"

# Objective 1: back on master
if [ "$branch" = "master" ]; then
  check "Objective 1: switched back to master" "true" "branch=$branch"
else
  check "Objective 1: switched back to master" "false" "branch=$branch"
fi

# Objective 2: fix branch still exists
if git -C "$REPO" show-ref --verify --quiet refs/heads/fix-incident-note; then
  check "Objective 2: fix branch exists" "true" "fix-incident-note present"
else
  check "Objective 2: fix branch exists" "false" "fix-incident-note missing"
fi

# Objective 3: merged note present on master with the follow-up line
note_lines=0
[ -f "$note" ] && note_lines=$(awk 'END {print NR}' "$note")
if [ -f "$note" ] && [ "$note_lines" -ge 3 ]; then
  check "Objective 3: merged note on master" "true" "lines=$note_lines"
else
  check "Objective 3: merged note on master" "false" "lines=$note_lines"
fi

# Objective 4: fix commit is an ancestor of master (merge actually happened)
if git -C "$REPO" merge-base --is-ancestor fix-incident-note master 2>/dev/null; then
  check "Objective 4: fix merged into master" "true" "fix-incident-note is ancestor of master"
else
  check "Objective 4: fix merged into master" "false" "fix commit not in master history"
fi

# Objective 5: scratch.txt still untracked
if printf '%s\n' "$status" | grep -qF '?? scratch.txt'; then
  check "Objective 5: scratch.txt untracked" "true" "?? scratch.txt"
else
  check "Objective 5: scratch.txt untracked" "false" "scratch.txt not untracked"
fi

# Objective 6: no other uncommitted changes (only the throwaway untracked file)
tracked_dirty="$(printf '%s\n' "$status" | grep -v '^?? ' | grep -v '^$' || true)"
if [ -z "$tracked_dirty" ]; then
  check "Objective 6: working tree clean" "true" "no staged/unstaged tracked changes"
else
  check "Objective 6: working tree clean" "false" "$tracked_dirty"
fi

# Objective 7: dated output saved
if ls "$LAB_DIR"/output/verify-*.txt >/dev/null 2>&1; then
  check "Objective 7: dated output saved" "true" "$(ls "$LAB_DIR"/output/verify-*.txt | head -1)"
else
  check "Objective 7: dated output saved" "false" "no output/verify-*.txt found"
fi

# Objective 8: lab README written
if [ -s "$LAB_DIR/README.md" ]; then
  check "Objective 8: lab README written" "true" "$LAB_DIR/README.md"
else
  check "Objective 8: lab README written" "false" "missing or empty"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
