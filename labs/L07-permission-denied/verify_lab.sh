#!/usr/bin/env bash
set -u

# L07 verify script. Drafted with AI help from checks.txt; I review every line
# and can explain it before this lab counts as done.
# Usage: ./verify_lab.sh [user@host]   (default: rocky@192.168.116.133)
# Prints [PASS]/[FAIL] per objective. Read-only: never changes Rocky or the repo.

TARGET="${1:-rocky@192.168.116.133}"
LAB_DIR="$(cd "$(dirname "$0")" && pwd)"
GIT_REPO="$HOME/labex-work/Git"
raw_file="$LAB_DIR/output/permissions-2026-12-23.txt"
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

# --- Objective 1: real dated script capture ---
if printf '%s\n' "$clean_text" | grep -q '^Script started on' &&
   printf '%s\n' "$clean_text" | grep -q '^Script done on'; then
  check "Objective 1: real dated script capture" "true" "$(grep -m1 '^Script started on' "$raw_file" | tr -d '\r')"
else
  check "Objective 1: real dated script capture" "false" "missing Script started / done headers in $raw_file"
fi

# --- Objective 2: practice workspace under ~/labex-work/L07 ---
if printf '%s\n' "$clean_text" | grep -qE '\$ mkdir .*labex-work/L07' &&
   printf '%s\n' "$clean_text" | grep -qE '\$ cd .*labex-work/L07'; then
  check "Objective 2: practice workspace created" "true" "labex-work/L07"
else
  check "Objective 2: practice workspace created" "false" "need mkdir and cd into labex-work/L07 in $raw_file"
fi

# --- Objective 3: mode bits inspected with ls -l ---
if printf '%s\n' "$clean_text" | grep -qE '\$ ls -l'; then
  check "Objective 3: mode bits inspected with ls -l" "true" "$(printf '%s\n' "$clean_text" | grep -m1 -E '^-[r-]{9}' | cut -c1-40)"
else
  check "Objective 3: mode bits inspected with ls -l" "false" "need ls -l in $raw_file"
fi

# --- Objective 4: real Permission denied on reading ticket.txt ---
if printf '%s\n' "$clean_text" | grep -qF 'cat: ticket.txt: Permission denied'; then
  check "Objective 4: read denial reproduced" "true" "cat: ticket.txt: Permission denied"
else
  check "Objective 4: read denial reproduced" "false" "need real cat denial in $raw_file"
fi

# --- Objective 5: read bit restored with chmod and cat succeeded ---
if printf '%s\n' "$clean_text" | grep -qE 'chmod.*(u\+r|[0-7]{3,4}).*ticket\.txt' &&
   printf '%s\n' "$clean_text" | grep -qF 'Northstar'; then
  check "Objective 5: read bit restored" "true" "chmod on ticket.txt + cat printed note content"
else
  check "Objective 5: read bit restored" "false" "need chmod ticket.txt and successful cat in $raw_file"
fi

# --- Objective 6: real Permission denied on running check.sh ---
if printf '%s\n' "$clean_text" | grep -qF './check.sh: Permission denied'; then
  check "Objective 6: execute denial reproduced" "true" "./check.sh: Permission denied"
else
  check "Objective 6: execute denial reproduced" "false" "need real ./check.sh denial in $raw_file"
fi

# --- Objective 7: execute bit restored with chmod and script ran ---
if printf '%s\n' "$clean_text" | grep -qE '\$ chmod (u\+x|g\+x|o\+x|a\+x|x|[0-7]{3,4})([[:space:]]|$) *check.sh' &&
   printf '%s\n' "$clean_text" | grep -qF 'L07 OK'; then
  check "Objective 7: execute bit restored" "true" "chmod on check.sh + ./check.sh printed L07 OK"
else
  check "Objective 7: execute bit restored" "false" "need chmod check.sh and successful ./check.sh in $raw_file"
fi

# --- Objective 8: live read-only final modes on Rocky, no sudo ---
live_modes="$(ssh -o BatchMode=yes -o ConnectTimeout=5 "$TARGET" 'stat -c "%a %n" ~/labex-work/L07/ticket.txt ~/labex-work/L07/check.sh 2>/dev/null' 2>/dev/null || true)"
ticket_mode="$(printf '%s\n' "$live_modes" | sed -n 's/^\([0-7]\{3,4\}\) .*ticket.txt$/\1/p' | head -1)"
script_mode="$(printf '%s\n' "$live_modes" | sed -n 's/^\([0-7]\{3,4\}\) .*check.sh$/\1/p' | head -1)"
sudo_used="$(printf '%s\n' "$clean_text" | grep -cE '\$ sudo([[:space:]]|$)' || true)"
owner_ticket=0
owner_script=0
if [ -n "$ticket_mode" ] && [ -n "$script_mode" ]; then
  owner_ticket=$(( (8#$ticket_mode / 64) % 8 ))
  owner_script=$(( (8#$script_mode / 64) % 8 ))
fi
if [ -n "$ticket_mode" ] && [ -n "$script_mode" ] &&
   [ $(( owner_ticket & 4 )) -gt 0 ] &&
   [ $(( owner_script & 1 )) -gt 0 ] &&
   [ "$sudo_used" -eq 0 ]; then
  check "Objective 8: final modes readable/runnable, no sudo" "true" "ticket.txt=$ticket_mode check.sh=$script_mode sudo=0"
else
  check "Objective 8: final modes readable/runnable, no sudo" "false" "live=[${live_modes:-unreachable}] sudo_lines=$sudo_used"
fi

# --- Objective 9: G07 working state in ~/labex-work/Git untouched ---
head_commit="$(git -C "$GIT_REPO" rev-parse HEAD 2>/dev/null || true)"
status="$(git -C "$GIT_REPO" status --porcelain=v1 2>/dev/null || true)"
tags="$(git -C "$GIT_REPO" tag -l v0.9.0 v1.0.0 2>/dev/null | tr '\n' ' ')"
stash="$(git -C "$GIT_REPO" stash list 2>/dev/null || true)"
if printf '%s' "$head_commit" | grep -q '^93e1656' &&
   printf '%s\n' "$status" | grep -qF 'M  incident-notes.md' &&
   printf '%s\n' "$status" | grep -qF '?? scratch.txt' &&
   printf '%s' "$tags" | grep -q 'v0.9.0' && printf '%s' "$tags" | grep -q 'v1.0.0' &&
   [ -z "$stash" ]; then
  check "Objective 9: G07 Git state untouched" "true" "HEAD=93e1656, staged df -h, ?? scratch.txt, tags v0.9.0/v1.0.0"
else
  check "Objective 9: G07 Git state untouched" "false" "HEAD=${head_commit:-?} status=[$status] tags=[$tags] stash=[$stash]"
fi

# --- Objective 10: dated raw session saved in lab folder ---
if [ -f "$raw_file" ] && [ -s "$raw_file" ]; then
  check "Objective 10: dated raw session saved" "true" "$(basename "$raw_file")"
else
  check "Objective 10: dated raw session saved" "false" "missing or empty: $raw_file"
fi

# --- Objective 11: lab README written ---
if [ -s "$LAB_DIR/README.md" ]; then
  check "Objective 11: lab README written" "true" "$LAB_DIR/README.md"
else
  check "Objective 11: lab README written" "false" "missing or empty"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
