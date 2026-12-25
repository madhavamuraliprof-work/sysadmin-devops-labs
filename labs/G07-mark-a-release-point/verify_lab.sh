#!/usr/bin/env bash
set -u

# G07 verify script. Drafted with AI help from checks.txt; I review every line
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

head_commit="$(git -C "$REPO" rev-parse HEAD 2>/dev/null || true)"
v100_type="$(git -C "$REPO" cat-file -t v1.0.0 2>/dev/null || true)"
v090_type="$(git -C "$REPO" cat-file -t v0.9.0 2>/dev/null || true)"
v100_commit="$(git -C "$REPO" rev-parse --verify 'v1.0.0^{commit}' 2>/dev/null || true)"
v090_commit="$(git -C "$REPO" rev-parse --verify 'v0.9.0^{commit}' 2>/dev/null || true)"
count="$(git -C "$REPO" rev-list --count 015faea..HEAD 2>/dev/null || true)"
status="$(git -C "$REPO" status --porcelain=v1 2>/dev/null || true)"
stash="$(git -C "$REPO" stash list 2>/dev/null || true)"

# Objective 1: v1.0.0 is an annotated tag object
if [ "$v100_type" = "tag" ]; then
  check "Objective 1: v1.0.0 is annotated" "true" "object type=$v100_type"
else
  check "Objective 1: v1.0.0 is annotated" "false" "object type=${v100_type:-missing} (expected tag)"
fi

# Objective 2: v1.0.0 points at HEAD (the G06 hotfix commit)
if [ -n "$v100_commit" ] && [ "$v100_commit" = "$head_commit" ]; then
  check "Objective 2: v1.0.0 points at HEAD" "true" "${v100_commit:0:7}"
else
  check "Objective 2: v1.0.0 points at HEAD" "false" "tag=${v100_commit:-missing} HEAD=${head_commit:0:7}"
fi

# Objective 3: annotated tag has tagger identity, date, and a message
tag_info="$(git -C "$REPO" for-each-ref --format='%(objecttype)|%(taggername)|%(taggeremail)|%(taggerdate:short)|%(contents:subject)' refs/tags/v1.0.0 2>/dev/null || true)"
tagger="$(printf '%s' "$tag_info" | cut -d'|' -f2)"
tag_date="$(printf '%s' "$tag_info" | cut -d'|' -f4)"
msg="$(printf '%s' "$tag_info" | cut -d'|' -f5)"
if [ -n "$tagger" ] &&
   printf '%s' "$tag_date" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' &&
   [ -n "$msg" ]; then
  check "Objective 3: tagger and message present" "true" "$tagger $tag_date [$msg]"
else
  check "Objective 3: tagger and message present" "false" "missing tagger/date/message"
fi

# Objective 4: v0.9.0 is a lightweight tag (points directly at a commit)
if [ "$v090_type" = "commit" ]; then
  check "Objective 4: v0.9.0 is lightweight" "true" "object type=$v090_type"
else
  check "Objective 4: v0.9.0 is lightweight" "false" "object type=${v090_type:-missing} (expected commit)"
fi

# Objective 5: v0.9.0 points at 015faea (G05 endpoint)
if [ -n "$v090_commit" ] &&
   [ "$(git -C "$REPO" rev-parse 015faea 2>/dev/null || true)" = "$v090_commit" ]; then
  check "Objective 5: v0.9.0 points at G05 endpoint" "true" "${v090_commit:0:7}"
else
  check "Objective 5: v0.9.0 points at G05 endpoint" "false" "tag=${v090_commit:-missing} expected=015faea"
fi

# Objective 6: no new commits on master since G06
if [ "$count" = "1" ]; then
  check "Objective 6: no new commits" "true" "commits since 015faea = $count"
else
  check "Objective 6: no new commits" "false" "commits since 015faea = ${count:-unknown} (expected 1)"
fi

# Objective 7: G06 working state intact (paused df -h line staged, scratch untracked, stash empty)
note="$REPO/incident-notes.md"
if [ -f "$note" ] && grep -qF 'df -h' "$note" &&
   printf '%s\n' "$status" | grep -qF 'M  incident-notes.md' &&
   printf '%s\n' "$status" | grep -qF '?? scratch.txt' && [ -z "$stash" ] &&
   [ -z "$(git -C "$REPO" diff 2>/dev/null || true)" ]; then
  check "Objective 7: G06 working state intact" "true" "staged df -h edit, ?? scratch.txt, empty stash"
else
  check "Objective 7: G06 working state intact" "false" "status=[$status] stash=[$stash]"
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
