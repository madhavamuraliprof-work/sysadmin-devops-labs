#!/usr/bin/env bash
set -u

# G05 verify script. Drafted with AI help from checks.txt; I review every line
# and can explain it before this lab counts as done.
# Usage: ./verify_lab.sh <path-to-practice-repo>
# Prints [PASS]/[FAIL] per objective. Read-only: never changes the repo.

if [ "$#" -ne 1 ]; then
  echo "[FAIL] usage: $0 <path-to-practice-repo>"
  exit 2
fi

REPO="$1"
LAB_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -d "$REPO" ] || [ ! -d "$REPO/.git" ]; then
  echo "[FAIL] git repo path does not exist or is not a repo: $REPO"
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

shopt -s nocasematch
note="$REPO/incident-notes.md"
status="$(git -C "$REPO" status --porcelain=v1 2>/dev/null || true)"
base="cc94e78" # G04 endpoint: earlier commits must stay in history
count="$(git -C "$REPO" rev-list --count "$base..HEAD" 2>/dev/null || true)"
msg_head="$(git -C "$REPO" log -1 --format=%s HEAD 2>/dev/null || true)"
msg_prev="$(git -C "$REPO" log -1 --format=%s HEAD~1 2>/dev/null || true)"
vague='^(fix|stuff|misc|update|changes|wip|git 1 is done)([[:space:]]|$)'

# Objective 1: exactly two new commits (message fix did not add a third commit)
if [ "$count" = "2" ]; then
  check "Objective 1: no extra commit from message fix" "true" "commits since $base = $count"
else
  check "Objective 1: no extra commit from message fix" "false" "commits since $base = ${count:-unknown} (expected 2)"
fi

# Objective 2: each of the two new commits is atomic (one file, one small edit)
atomic="true"
detail=""
for rev in HEAD HEAD~1; do
  files="$(git -C "$REPO" diff-tree --no-commit-id --name-only -r "$rev" 2>/dev/null || true)"
  added="$(git -C "$REPO" show --format= --numstat "$rev" 2>/dev/null | awk '{s+=$1} END {print s+0}')"
  detail="$detail $rev: files=[$files] +$added"
  if [ "$files" != "incident-notes.md" ] || [ "$added" -lt 1 ] || [ "$added" -gt 2 ]; then
    atomic="false"
  fi
done
check "Objective 2: two atomic commits" "$atomic" "$detail"

# Objective 3: both commit messages describe their change, not vague words
specific="true"
if [[ "$msg_head" =~ $vague ]] || [[ ! "$msg_head" =~ (log|journal) ]]; then specific="false"; fi
if [[ "$msg_prev" =~ $vague ]] || [[ ! "$msg_prev" =~ (port|socket|process|ss) ]]; then specific="false"; fi
check "Objective 3: specific commit messages" "$specific" "HEAD~1=[$msg_prev] HEAD=[$msg_head]"

# Objective 4: earlier G04 history was not rewritten
if git -C "$REPO" merge-base --is-ancestor "$base" HEAD 2>/dev/null; then
  check "Objective 4: earlier history intact" "true" "$base is ancestor of HEAD"
else
  check "Objective 4: earlier history intact" "false" "$base not in HEAD history"
fi

# Objective 5: existing note lines preserved plus both new lines
missing=""
if [ -f "$note" ]; then
  for token in 'nginx fails' 'uptime -p' 'uname -a' 'df to check space' 'ss -tulnp'; do
    grep -qF "$token" "$note" || missing="$missing $token"
  done
  # journalctl already appears on line 1; require the new log line below line 1
  tail -n +2 "$note" | grep -qF 'journalctl' || missing="$missing new journalctl line"
else
  missing=" (incident-notes.md missing)"
fi
if [ -z "$missing" ]; then
  check "Objective 5: note content preserved and extended" "true" "all expected lines found"
else
  check "Objective 5: note content preserved and extended" "false" "missing:$missing"
fi

# Objective 6: tracked tree clean, scratch.txt still untracked
tracked_dirty="$(printf '%s\n' "$status" | grep -v '^?? ' | grep -v '^$' || true)"
if [ -z "$tracked_dirty" ]; then
  check "Objective 6a: no staged/unstaged tracked changes" "true" "tracked tree clean"
else
  check "Objective 6a: no staged/unstaged tracked changes" "false" "$tracked_dirty"
fi
if printf '%s\n' "$status" | grep -qF '?? scratch.txt'; then
  check "Objective 6b: scratch.txt still untracked" "true" "?? scratch.txt"
else
  check "Objective 6b: scratch.txt still untracked" "false" "not found as untracked"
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
