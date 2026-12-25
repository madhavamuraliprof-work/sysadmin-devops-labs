#!/usr/bin/env bash
set -u

# G06 verify script. Drafted with AI help from checks.txt; I review every line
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
base="015faea" # G05 endpoint: earlier commits must stay intact
count="$(git -C "$REPO" rev-list --count "$base..HEAD" 2>/dev/null || true)"
msg="$(git -C "$REPO" log -1 --format=%s HEAD 2>/dev/null || true)"
committed_note="$(git -C "$REPO" show HEAD:incident-notes.md 2>/dev/null || true)"
vague='^(fix|stuff|misc|update|changes|wip)([[:space:]]|$)'

# Objective 1: exactly one new hotfix commit on top of G05, on master
branch="$(git -C "$REPO" branch --show-current 2>/dev/null || true)"
if [ "$branch" = "master" ] && [ "$count" = "1" ] &&
   git -C "$REPO" merge-base --is-ancestor "$base" HEAD 2>/dev/null; then
  check "Objective 1: one hotfix commit on master" "true" "branch=$branch, commits since $base=$count"
else
  check "Objective 1: one hotfix commit on master" "false" "branch=$branch, commits since $base=${count:-unknown}"
fi

# Objective 2: hotfix commit is atomic and has a specific message
files="$(git -C "$REPO" diff-tree --no-commit-id --name-only -r HEAD 2>/dev/null || true)"
added="$(git -C "$REPO" show --format= --numstat HEAD 2>/dev/null | awk '{s+=$1} END {print s+0}')"
if [ "$files" = "incident-notes.md" ] && [ "$added" -ge 1 ] && [ "$added" -le 2 ] &&
   [[ "$msg" =~ (status|service|nginx) ]] && [[ ! "$msg" =~ $vague ]]; then
  check "Objective 2: atomic hotfix commit with clear message" "true" "files=[$files] +$added msg=[$msg]"
else
  check "Objective 2: atomic hotfix commit with clear message" "false" "files=[$files] +$added msg=[$msg]"
fi

# Objective 3: paused df -h edit stayed out of the hotfix commit
if printf '%s\n' "$committed_note" | grep -qF 'df -h'; then
  check "Objective 3: paused edit kept out of hotfix" "false" "df -h found in HEAD:incident-notes.md"
else
  check "Objective 3: paused edit kept out of hotfix" "true" "df -h not in committed hotfix"
fi

# Objective 4: hotfix line is committed
if printf '%s\n' "$committed_note" | grep -qF 'systemctl status nginx'; then
  check "Objective 4: hotfix line committed" "true" "systemctl status nginx in HEAD"
else
  check "Objective 4: hotfix line committed" "false" "systemctl status nginx missing from HEAD"
fi

# Objective 5: paused df -h line restored in working tree, still uncommitted
wip="false"
detail=""
if [ -f "$note" ] && grep -qF 'df -h' "$note"; then
  detail="df -h present in working file"
  if printf '%s\n' "$committed_note" | grep -qF 'df -h'; then
    detail="$detail; but already in HEAD"
  elif printf '%s\n' "$status" | grep -Eq '^( M|M |MM) incident-notes\.md$'; then
    wip="true"
    detail="$detail; uncommitted modification present"
  else
    detail="$detail; no uncommitted incident-notes.md change"
  fi
else
  detail="df -h missing from working file"
fi
if [ -f "$note" ] && grep -Eq '^(<<<<<<<|=======|>>>>>>>)' "$note"; then
  wip="false"
  detail="$detail; conflict markers still present"
fi
check "Objective 5: paused edit restored uncommitted" "$wip" "$detail"

# Objective 6: stash list empty after restore
stash="$(git -C "$REPO" stash list 2>/dev/null || true)"
if [ -z "$stash" ]; then
  check "Objective 6: stash cleaned up" "true" "stash list empty"
else
  check "Objective 6: stash cleaned up" "false" "$stash"
fi

# Objective 7: conflict resolved, scratch.txt still untracked
unmerged="$(git -C "$REPO" ls-files -u 2>/dev/null || true)"
if [ -z "$unmerged" ]; then
  check "Objective 7a: conflict resolved" "true" "no unmerged index entries"
else
  check "Objective 7a: conflict resolved" "false" "unmerged index entries present"
fi
if printf '%s\n' "$status" | grep -qF '?? scratch.txt'; then
  check "Objective 7b: scratch.txt untracked" "true" "?? scratch.txt"
else
  check "Objective 7b: scratch.txt untracked" "false" "not found as untracked"
fi

# Objective 8: dated output saved
if ls "$LAB_DIR"/output/verify-*.txt >/dev/null 2>&1; then
  check "Objective 8: dated output saved" "true" "$(ls "$LAB_DIR"/output/verify-*.txt | head -1)"
else
  check "Objective 8: dated output saved" "false" "no output/verify-*.txt found"
fi

# Objective 9: lab README written
if [ -s "$LAB_DIR/README.md" ]; then
  check "Objective 9: lab README written" "true" "$LAB_DIR/README.md"
else
  check "Objective 9: lab README written" "false" "missing or empty"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
