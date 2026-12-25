#!/usr/bin/env bash
set -u

# G01 verify script (written for this lab). Usage: ./verify_lab.sh <path-to-repo>
# Prints [PASS]/[FAIL] per objective. Handles bad input.

if [ "$#" -ne 1 ]; then
  echo "[FAIL] usage: $0 <path-to-repo>"
  exit 2
fi

REPO="$1"
if [ ! -d "$REPO" ]; then
  echo "[FAIL] repo path does not exist: $REPO"
  exit 2
fi

pass=0
fail=0

check() {
  local name="$1"
  local ok="$2"
  local detail="$3"
  if [ "$ok" = "true" ]; then
    echo "[PASS] $name"
    [ -n "$detail" ] && echo "       $detail"
    pass=$((pass+1))
  else
    echo "[FAIL] $name"
    [ -n "$detail" ] && echo "       $detail"
    fail=$((fail+1))
  fi
}

# Objective 1: is a git repo in workspace path
if git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  check "Objective 1: git repo exists" "true" "path=$REPO"
else
  check "Objective 1: git repo exists" "false" "not a git repo: $REPO"
fi

# Objective 2: local user.name and user.email configured
name="$(git -C "$REPO" config --local --get user.name 2>/dev/null || true)"
email="$(git -C "$REPO" config --local --get user.email 2>/dev/null || true)"
if [ -n "$name" ] && [ -n "$email" ]; then
  check "Objective 2: local identity configured" "true" "user.name=$name user.email=$email"
else
  check "Objective 2: local identity configured" "false" "user.name='${name}' user.email='${email}'"
fi

# Objective 3: notebook file exists with content and commit in history
file_count="$(find "$REPO" -maxdepth 2 -not -path "$REPO/.git/*" -not -path "$REPO/.git" -type f 2>/dev/null | wc -l | tr -d ' ')"
commit_count="$(git -C "$REPO" rev-list --count HEAD 2>/dev/null || echo 0)"
if [ "$file_count" -ge 1 ] && [ "$commit_count" -ge 1 ]; then
  first_file="$(find "$REPO" -maxdepth 2 -not -path "$REPO/.git/*" -not -path "$REPO/.git" -type f 2>/dev/null | head -n 1)"
  check "Objective 3: notebook file committed in history" "true" "files=$file_count commits=$commit_count sample=$first_file"
else
  check "Objective 3: notebook file committed in history" "false" "files=$file_count commits=$commit_count"
fi

# Objective 4: clean working tree and branch exists with >=1 commit
branch="$(git -C "$REPO" branch --show-current 2>/dev/null || true)"
dirty="$(git -C "$REPO" status --porcelain 2>/dev/null || true)"
if [ -n "$branch" ] && [ -z "$dirty" ] && [ "$commit_count" -ge 1 ]; then
  check "Objective 4: clean repo on a branch with commit" "true" "branch=$branch commits=$commit_count"
else
  check "Objective 4: clean repo on a branch with commit" "false" "branch='${branch}' dirty='${dirty}' commits=$commit_count"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
