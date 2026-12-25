#!/usr/bin/env bash
set -u

# G02 verify script. Drafted/formatted with AI help from my checks; tested locally on 2026-12-20.
# I review every line and can explain it before this lab counts as done.
# Usage: ./verify_lab.sh <path-to-repo>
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
  local name="$1" ok="$2" detail="$3"
  if [ "$ok" = "true" ]; then
    echo "[PASS] $name"; [ -n "$detail" ] && echo "       $detail"; pass=$((pass+1))
  else
    echo "[FAIL] $name"; [ -n "$detail" ] && echo "       $detail"; fail=$((fail+1))
  fi
}

if git -C "$REPO" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  check "Objective 1: git repo exists" "true" "path=$REPO"
else
  check "Objective 1: git repo exists" "false" "not a git repo: $REPO"
fi

name="$(git -C "$REPO" config --local --get user.name 2>/dev/null || true)"
email="$(git -C "$REPO" config --local --get user.email 2>/dev/null || true)"
if [ -n "$name" ] && [ -n "$email" ]; then
  check "Objective 2: local identity configured" "true" "user.name=$name user.email=$email"
else
  check "Objective 2: local identity configured" "false" "user.name='${name}' user.email='${email}'"
fi

origin_out="$(git -C "$REPO" config --list --show-origin 2>/dev/null | grep 'user\.' || true)"
if echo "$origin_out" | grep -q '\.git/config'; then
  check "Objective 3: config source visible (show-origin)" "true" "local source found in .git/config"
else
  check "Objective 3: config source visible (show-origin)" "false" "no local user.* source in show-origin output"
fi

branch="$(git -C "$REPO" branch --show-current 2>/dev/null || true)"
dirty="$(git -C "$REPO" status --porcelain 2>/dev/null || true)"
if [ -n "$branch" ] && [ -z "$dirty" ]; then
  check "Objective 4: repo clean on a branch" "true" "branch=$branch"
else
  check "Objective 4: repo clean on a branch" "false" "branch='${branch}' dirty='${dirty}'"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
