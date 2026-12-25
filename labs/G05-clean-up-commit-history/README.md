# Lab G05: Clean up commit history before review

Date: 2026-12-22   Distro: Kali Linux (VM)

## Objective
- Make small, atomic commits — one logical change per commit.
- Correct a sloppy/vague message on the most recent commit without adding an extra commit.
- Preserve all existing note content, keep `scratch.txt` untracked, and leave no staged/unstaged tracked changes.

## Checks written before verification
See `checks.txt` — recent history, per-commit file/line stats, commit count since `cc94e78`, note content, and working tree state.

## What actually happened (observed 2026-12-22)
- Added the `ss -tulnp` line and the `journalctl` line as two separate commits on `master`: `a4d5e9d` (+2 lines, including a blank line) and `42905da` (+1 line).
- While fixing the second commit's message, ran a `revert` of `42905da` (`c8ab6c4`), which deleted the `journalctl` line, and then amended that revert commit (`e59a4eb`). Verify showed 3 commits since `cc94e78`, `HEAD` with +0 lines, and the new journalctl line missing.
- Soft-reset to `42905da`: the revert commit disappeared, but its line deletion stayed as an unstaged `M incident-notes.md`, so the line was still gone on disk.
- Restored `incident-notes.md` from `HEAD`, then amended `42905da` in place to `015faea` with the message `logs checking  incident report fixed`.
- Final state: 2 commits above `cc94e78`, each touching only `incident-notes.md` (+2 and +1), all old and new note lines present, tracked tree clean, `?? scratch.txt` unchanged.

## What broke
- Reverted the logs commit and amended the revert commit instead of amending the logs commit. `git log --oneline -4` and `verify_lab.sh` showed 3 commits since `cc94e78`, `HEAD: files=[incident-notes.md] +0`, and `missing: new journalctl line`.
- After the soft-reset, `git status --short` showed `M incident-notes.md`: the working copy still had the deleted line.
- Fixed by restoring `incident-notes.md` from `HEAD` and amending the logs commit's message in place.

## Verify
`./verify_lab.sh ~/labex-work/Git  ->  output/verify-2026-12-22.txt`
Raw check output: `output/checks-2026-12-22.txt`
Result: 9 pass, 0 fail (after the earlier failed runs recorded in the same dated file).

## Interview answers
1. `--amend` replaces the latest commit in place (same commit count) so only its message changes; a `revert` does not go back or erase the old commit — it creates a new commit that undoes that commit's changes, which is why the count went up to 3.
2. The soft reset moved `HEAD` back to `42905da` but left the revert's deletion as an unstaged modification (`M incident-notes.md`), so the working copy on disk still lacked the `journalctl` line until it was restored from `HEAD`.
3. `git status --short` shows staged vs unstaged changes (first/second column) and `??` untracked files; `git log --oneline` shows the commit list and messages; `cat incident-notes.md` shows the actual note contents. Checking for `journalctl` anywhere in the file was weak because it was already on line 1, so the check needed to look below line 1.

## Checklist
- [x] Checks written
- [x] Verifier passes all objectives
- [x] Dated output saved
- [x] Three questions answered
- [x] Redone alone
