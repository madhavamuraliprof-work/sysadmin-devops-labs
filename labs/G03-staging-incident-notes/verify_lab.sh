#!/usr/bin/env bash
set -u

# G03 verify script. Drafted with AI help from my checks; tested locally on 2026-12-21.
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

status="$(git -C "$REPO" status --porcelain=v1 2>/dev/null || true)"
note="$REPO/incident-notes.md"

# Objective 1: both files created
if [ -f "$note" ] && [ -f "$REPO/scratch.txt" ]; then
  check "Objective 1: both files created" "true" "incident-notes.md, scratch.txt present"
else
  check "Objective 1: both files created" "false" "one or both files missing"
fi

# Objective 2: note is realistic (not the placeholder), has some content
chars=0
[ -f "$note" ] && chars=$(wc -c < "$note")
if [ -f "$note" ] && [ "$chars" -gt 20 ] && ! grep -qF "a short realistic note: timestamp" "$note"; then
  check "Objective 2: realistic incident note" "true" "bytes=$chars"
else
  check "Objective 2: realistic incident note" "false" "bytes=$chars or placeholder text found"
fi

# Objective 3: incident-notes.md is staged (A  = staged new, AM = staged + unstaged edit)
note_line="$(printf '%s\n' "$status" | grep -E 'incident-notes\.md$' || true)"
if printf '%s\n' "$note_line" | grep -qE '^A[M]?[[:space:]]+incident-notes\.md$'; then
  check "Objective 3: incident-notes.md staged" "true" "$note_line"
else
  check "Objective 3: incident-notes.md staged" "false" "${note_line:-not staged}"
fi

# Objective 4: scratch.txt is untracked
scratch_line="$(printf '%s\n' "$status" | grep -F 'scratch.txt' || true)"
if printf '%s\n' "$scratch_line" | grep -qF '?? scratch.txt'; then
  check "Objective 4: scratch.txt untracked" "true" "$scratch_line"
else
  check "Objective 4: scratch.txt untracked" "false" "${scratch_line:-not untracked}"
fi

# Objective 5: no new commit (baseline before this lab)
head="$(git -C "$REPO" rev-parse --short HEAD 2>/dev/null || true)"
if [ "$head" = "9ca826c" ]; then
  check "Objective 5: no new commit" "true" "HEAD=$head"
else
  check "Objective 5: no new commit" "false" "HEAD=$head (expected 9ca826c)"
fi

# Objective 6: dated output saved in this lab folder
if ls "$LAB_DIR"/output/verify-*.txt >/dev/null 2>&1; then
  check "Objective 6: dated output saved" "true" "$(ls "$LAB_DIR"/output/verify-*.txt | head -1)"
else
  check "Objective 6: dated output saved" "false" "no output/verify-*.txt found"
fi

# Objective 7: lab README written
if [ -s "$LAB_DIR/README.md" ]; then
  check "Objective 7: lab README written" "true" "$LAB_DIR/README.md"
else
  check "Objective 7: lab README written" "false" "missing or empty"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
