# Lab G03: Track and stage incident notes correctly

Date: 2026-12-21   Distro: Kali Linux (VM)   Time taken: in progress

## Objective
- Control exactly what enters the staging area.
- Read `status` output to tell untracked, staged, and unstaged changes apart.
- Recover from a bad stage or an unwanted edit without losing the correct version.
- Leave `incident-notes.md` staged, `scratch.txt` untracked, and make no new commit.

## Checks written before starting
See `checks.txt` — status, staged/unstaged diffs, log, and file contents.

## What has actually happened so far (observed 2026-12-21)
- Both files exist in `~/labex-work/Git`: `incident-notes.md`, `scratch.txt`.
- `incident-notes.md` contains a real note (timestamp + nginx restart/log check + uptime command), not placeholder text.
- `scratch.txt` contains throwaway text.
- Practice repo HEAD is still `9ca826c` — no new commit.
- Current status is `?? incident-notes.md` and `?? scratch.txt` — both untracked. The staged state from the objective is not in place yet.

## What broke
None reported.

## Final state verified
- `incident-notes.md` staged (`A  incident-notes.md`)
- `scratch.txt` untracked (`?? scratch.txt`)
- HEAD still `9ca826c` — no new commit
- All 7 verifier objectives pass

## Verify
`./verify_lab.sh ~/labex-work/Git  ->  output/verify-script-2026-12-21.txt`
Raw check output: `output/verify-2026-12-21.txt`
Result: 7 pass, 0 fail.

## Interview answers
1. `A  incident-notes.md` means the file is staged (added) and will go into the next commit. `?? scratch.txt` means it is untracked and is not included in a commit.
2. `A` is the staged new file; `M` is a later edit in the working tree that is not staged. `git restore <file>` discards only the working-tree edit and keeps the staged copy.
3. `git restore --staged scratch.txt` removes it from the index, so it goes back to untracked. `git restore scratch.txt` restores a tracked file's working copy from the index — it does nothing useful for a truly untracked file.

## Checklist
- [x] Checks written before starting
- [x] Verifier fails on broken state, passes on fixed one
- [x] Dated output saved
- [x] Redone alone
- [x] Three questions answered
