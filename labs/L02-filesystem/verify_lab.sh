#!/usr/bin/env bash
set -u

# L02 verify script. Drafted with AI help from checks.txt; I review every line
# and can explain it before this lab counts as done.
# Usage: ./verify_lab.sh   (run from this lab folder on Kali)
# Prints [PASS]/[FAIL] per objective. Read-only: never changes Rocky or the repo.

LAB_DIR="$(cd "$(dirname "$0")" && pwd)"
GIT_REPO="$HOME/labex-work/Git"
raw_file="$LAB_DIR/output/filesystem-2026-12-23.txt"
clean_text="$(sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\x1b\]0;[^\x07]*\x07//g; s/\x1b\[K//g' "$raw_file" 2>/dev/null | tr -d '\r' || true)"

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

# --- Objective 1: starting directory shown with pwd ---
if printf '%s\n' "$clean_text" | grep -qE '\[rocky@localhost ~\]\$ pwd' &&
   printf '%s\n' "$clean_text" | grep -qxF '/home/rocky'; then
  check "Objective 1: starting directory shown with pwd" "true" "pwd -> /home/rocky"
else
  check "Objective 1: starting directory shown with pwd" "false" "need pwd and /home/rocky in $raw_file"
fi

# --- Objective 2: plain listing with ls ---
if printf '%s\n' "$clean_text" | grep -qE '\[rocky@localhost ~\]\$ ls([[:space:]]|$)' &&
   printf '%s\n' "$clean_text" | grep -qF 'L01-orientation-2026-12-23.txt'; then
  check "Objective 2: plain listing with ls" "true" "ls output captured"
else
  check "Objective 2: plain listing with ls" "false" "need plain ls command and its output in $raw_file"
fi

# --- Objective 3: hidden entries with ls -a ---
if printf '%s\n' "$clean_text" | grep -qE '\[rocky@localhost ~\]\$ ls -a' &&
   printf '%s\n' "$clean_text" | grep -qF '.bash_history' &&
   printf '%s\n' "$clean_text" | grep -qF '..'; then
  check "Objective 3: hidden entries with ls -a" "true" "dotfiles and . / .. shown"
else
  check "Objective 3: hidden entries with ls -a" "false" "need ls -a and hidden entries in $raw_file"
fi

# --- Objective 4: relative move up (cd ..) confirmed with pwd ---
if printf '%s\n' "$clean_text" | grep -qE '\$ cd \.\.' &&
   printf '%s\n' "$clean_text" | grep -qxF '/home'; then
  check "Objective 4: relative move up confirmed" "true" "cd .. -> /home"
else
  check "Objective 4: relative move up confirmed" "false" "need cd .. and /home in $raw_file"
fi

# --- Objective 5: relative cd rocky and absolute cd /home/rocky ---
if printf '%s\n' "$clean_text" | grep -qE '\$ cd rocky' &&
   printf '%s\n' "$clean_text" | grep -qE '\$ cd /home/rocky' &&
   printf '%s\n' "$clean_text" | grep -qxF '/home/rocky'; then
  check "Objective 5: relative and absolute paths used" "true" "cd rocky + cd /home/rocky"
else
  check "Objective 5: relative and absolute paths used" "false" "need cd rocky and cd /home/rocky in $raw_file"
fi

# --- Objective 6: interactive prompt captured ---
if printf '%s\n' "$clean_text" | grep -qF '[rocky@localhost'; then
  check "Objective 6: interactive prompt captured" "true" "[rocky@localhost ~]$"
else
  check "Objective 6: interactive prompt captured" "false" "prompt not found in $raw_file"
fi

# --- Objective 7: real dated script capture ---
if printf '%s\n' "$clean_text" | grep -q '^Script started on' &&
   printf '%s\n' "$clean_text" | grep -q '^Script done on'; then
  check "Objective 7: real dated script capture" "true" "$(grep -m1 '^Script started on' "$raw_file" | tr -d '\r')"
else
  check "Objective 7: real dated script capture" "false" "missing Script started / done headers in $raw_file"
fi

# --- Objective 8: G07 working state in ~/labex-work/Git untouched ---
head_commit="$(git -C "$GIT_REPO" rev-parse HEAD 2>/dev/null || true)"
status="$(git -C "$GIT_REPO" status --porcelain=v1 2>/dev/null || true)"
tags="$(git -C "$GIT_REPO" tag -l v0.9.0 v1.0.0 2>/dev/null | tr '\n' ' ')"
stash="$(git -C "$GIT_REPO" stash list 2>/dev/null || true)"
if printf '%s' "$head_commit" | grep -q '^93e1656' &&
   printf '%s\n' "$status" | grep -qF 'M  incident-notes.md' &&
   printf '%s\n' "$status" | grep -qF '?? scratch.txt' &&
   printf '%s' "$tags" | grep -q 'v0.9.0' && printf '%s' "$tags" | grep -q 'v1.0.0' &&
   [ -z "$stash" ]; then
  check "Objective 8: G07 Git state untouched" "true" "HEAD=93e1656, staged df -h, ?? scratch.txt, tags v0.9.0/v1.0.0"
else
  check "Objective 8: G07 Git state untouched" "false" "HEAD=${head_commit:-?} status=[$status] tags=[$tags] stash=[$stash]"
fi

# --- Objective 9: dated raw session saved in lab folder ---
if [ -f "$raw_file" ] && [ -s "$raw_file" ]; then
  check "Objective 9: dated raw session saved" "true" "$(basename "$raw_file")"
else
  check "Objective 9: dated raw session saved" "false" "missing or empty: $raw_file"
fi

# --- Objective 10: lab README written ---
if [ -s "$LAB_DIR/README.md" ]; then
  check "Objective 10: lab README written" "true" "$LAB_DIR/README.md"
else
  check "Objective 10: lab README written" "false" "missing or empty"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
