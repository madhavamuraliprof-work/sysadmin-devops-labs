#!/usr/bin/env bash
set -u

# L01 verify script. Drafted with AI help from checks.txt; I review every line
# and can explain it before this lab counts as done.
# Usage: ./verify_lab.sh [user@host]   (default: rocky@192.168.116.133)
# Prints [PASS]/[FAIL] per objective. Read-only: never changes Rocky or the repo.

TARGET="${1:-rocky@192.168.116.133}"
LAB_DIR="$(cd "$(dirname "$0")" && pwd)"
GIT_REPO="$HOME/labex-work/Git"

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

# --- Remote read-only facts (one SSH connection) ---
remote="$(ssh -o BatchMode=yes -o ConnectTimeout=5 "$TARGET" 'bash -s' <<'REMOTE' 2>/dev/null || true
id -un
id -u
printf 'HOME=%s\n' "$HOME"
hostname
grep -E '^(NAME|VERSION|ID)=' /etc/os-release
uname -r
date +%F
pwd
command -v dnf || true
command -v rpm || true
getenforce
firewall-cmd --state 2>&1 || true
REMOTE
)"
if [ -z "$remote" ]; then
  echo "[FAIL] SSH read-only connection to $TARGET failed (key auth required, no password)"
  exit 2
fi

# Interactive prompt (PTY, non-login interactive Bash)
ps1="$(ssh -tt -o BatchMode=yes -o ConnectTimeout=5 "$TARGET" 'bash -ic "printf %s \"\$PS1\"" 2>/dev/null' 2>/dev/null | tr -d '\r' | tail -1 || true)"

# Trainee's recorded Rocky sessions (two real script captures, both copied from Rocky)
raw_file="$LAB_DIR/output/orientation-2026-12-23.txt"
extra_file="$LAB_DIR/output/orientation-selinux-2026-12-23.txt"
raw_text="$(cat "$raw_file" "$extra_file" 2>/dev/null || true)"

# Parse remote facts
id_user="$(printf '%s\n' "$remote" | sed -n '1p')"
id_uid="$(printf '%s\n' "$remote" | sed -n '2p')"
r_home="$(printf '%s\n' "$remote" | sed -n 's/^HOME=//p' | head -1)"
r_host="$(printf '%s\n' "$remote" | sed -n '4p')"
r_os="$(printf '%s\n' "$remote" | grep -E '^(NAME|VERSION|ID)=' | tr '\n' ' ')"
r_kernel="$(printf '%s\n' "$remote" | grep -E 'el[0-9]+' | head -1)"
r_date="$(printf '%s\n' "$remote" | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' | head -1)"
r_pwd="$(printf '%s\n' "$remote" | grep -E '^/' | head -1)"
r_dnf="$(printf '%s\n' "$remote" | grep -E '^/.*dnf$' | head -1)"
r_rpm="$(printf '%s\n' "$remote" | grep -E '^/.*rpm$' | head -1)"
r_selinux="$(printf '%s\n' "$remote" | grep -E '^(Enforcing|Permissive|Disabled)$' | head -1)"
r_fw="$(printf '%s\n' "$remote" | grep -E '^(running|not running|Authorization failed|ERROR:)' | head -1)"

# --- Objective 1: identity ---
if [ "$id_user" = "rocky" ] && [ "$id_uid" = "1000" ] && [ "$r_home" = "/home/rocky" ] &&
   printf '%s\n' "$raw_text" | grep -q 'rocky'; then
  check "Objective 1: Rocky identity confirmed" "true" "user=$id_user uid=$id_uid home=$r_home (in raw output)"
else
  check "Objective 1: Rocky identity confirmed" "false" "user=${id_user:-?} uid=${id_uid:-?} home=${r_home:-?} raw_file=${raw_file:-missing}"
fi

# --- Objective 2: host, OS, kernel ---
if [ "$r_host" = "localhost.localdomain" ] &&
   printf '%s' "$r_os" | grep -q 'NAME="Rocky Linux"' &&
   [ -n "$r_kernel" ] &&
   printf '%s\n' "$raw_text" | grep -q 'Rocky Linux' &&
   printf '%s\n' "$raw_text" | grep -q 'localhost.localdomain' &&
   printf '%s\n' "$raw_text" | grep -q 'el9'; then
  check "Objective 2: host, OS, kernel confirmed" "true" "host=$r_host kernel=$r_kernel"
else
  check "Objective 2: host, OS, kernel confirmed" "false" "host=${r_host:-?} os=${r_os:-?} kernel=${r_kernel:-?}"
fi

# --- Objective 3: location and date ---
if [ "$r_pwd" = "/home/rocky" ] &&
   printf '%s\n' "$r_date" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' &&
   printf '%s\n' "$raw_text" | grep -qF '/home/rocky' &&
   printf '%s\n' "$raw_text" | grep -qE '[0-9]{4}-[0-9]{2}-[0-9]{2}'; then
  check "Objective 3: location and date confirmed" "true" "pwd=$r_pwd date=$r_date"
else
  check "Objective 3: location and date confirmed" "false" "pwd=${r_pwd:-?} date=${r_date:-?}"
fi

# --- Objective 4: interactive prompt format ---
if printf '%s' "$ps1" | grep -q '\\u' &&
   printf '%s' "$ps1" | grep -q '\\h' &&
   printf '%s' "$ps1" | grep -q '\\W' &&
   printf '%s' "$ps1" | grep -q '\\\$' &&
   printf '%s\n' "$raw_text" | grep -qE '\[rocky@localhost|\\u@\\h'; then
  check "Objective 4: prompt format read" "true" "PS1=[$ps1] (explanation checked in interview)"
else
  check "Objective 4: prompt format read" "false" "PS1=[${ps1:-missing}], raw prompt not captured in $raw_file"
fi

# --- Objective 5: built-in help used + one real syntax error captured ---
if printf '%s\n' "$raw_text" | grep -qiE -- '--help|(^|[[:space:]])man[[:space:]]' &&
   printf '%s\n' "$raw_text" | grep -qiE -- 'invalid option|unrecognized option|command not found|usage:|Try .--help'; then
  check "Objective 5: help and syntax error captured" "true" "help output + real error message in raw output"
else
  check "Objective 5: help and syntax error captured" "false" "need --help/man use and one real error message in $raw_file"
fi

# --- Objective 6: read-only RHEL/RHCSA facts ---
if [ -n "$r_dnf" ] && [ -n "$r_rpm" ] && [ "$r_selinux" = "Enforcing" ] &&
   printf '%s\n' "$raw_text" | grep -q 'dnf' &&
   printf '%s\n' "$raw_text" | grep -q 'rpm' &&
   printf '%s\n' "$raw_text" | grep -q 'Enforcing'; then
  check "Objective 6: RHEL/RHCSA facts noted" "true" "dnf/rpm present, SELinux=$r_selinux, firewalld note=${r_fw:-not captured}"
else
  check "Objective 6: RHEL/RHCSA facts noted" "false" "dnf=${r_dnf:-?} rpm=${r_rpm:-?} SELinux=${r_selinux:-?}"
fi

# --- Objective 7: G07 working state in ~/labex-work/Git untouched ---
head_commit="$(git -C "$GIT_REPO" rev-parse HEAD 2>/dev/null || true)"
status="$(git -C "$GIT_REPO" status --porcelain=v1 2>/dev/null || true)"
tags="$(git -C "$GIT_REPO" tag -l v0.9.0 v1.0.0 2>/dev/null | tr '\n' ' ')"
stash="$(git -C "$GIT_REPO" stash list 2>/dev/null || true)"
if printf '%s' "$head_commit" | grep -q '^93e1656' &&
   printf '%s\n' "$status" | grep -qF 'M  incident-notes.md' &&
   printf '%s\n' "$status" | grep -qF '?? scratch.txt' &&
   printf '%s' "$tags" | grep -q 'v0.9.0' && printf '%s' "$tags" | grep -q 'v1.0.0' &&
   [ -z "$stash" ]; then
  check "Objective 7: G07 Git state untouched" "true" "HEAD=93e1656, staged df -h, ?? scratch.txt, tags v0.9.0/v1.0.0"
else
  check "Objective 7: G07 Git state untouched" "false" "HEAD=${head_commit:-?} status=[$status] tags=[$tags] stash=[$stash]"
fi

# --- Objective 8: trainee's dated raw sessions saved in lab folder ---
if [ -f "$raw_file" ] && [ -s "$raw_file" ] && [ -f "$extra_file" ] && [ -s "$extra_file" ]; then
  check "Objective 8: dated raw sessions saved" "true" "$(basename "$raw_file") + $(basename "$extra_file")"
else
  check "Objective 8: dated raw sessions saved" "false" "missing or empty: $raw_file / $extra_file"
fi

# --- Objective 9: lab README written ---
if [ -s "$LAB_DIR/README.md" ]; then
  check "Objective 9: lab README written" "true" "$LAB_DIR/README.md"
else
  check "Objective 9: lab README written" "false" "missing or empty"
fi

echo "---"
echo "RESULT: $pass pass, $fail fail"
[ "$fail" -eq 0 ]
