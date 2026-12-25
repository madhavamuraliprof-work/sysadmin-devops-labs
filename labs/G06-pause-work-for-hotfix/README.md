# Lab G06: Pause work for an urgent hotfix

Date: 2026-12-22   Distro: Kali Linux (VM)

## Objective
- Set aside unfinished work cleanly, commit only the hotfix on `master`, then restore your unfinished work.
- Prove the unfinished line stayed out of the hotfix commit and came back afterward.
- Keep `scratch.txt` untracked and leave no staged changes.

## Checks written before verification
See `checks.txt` — hotfix commit contents, paused line kept out of `HEAD`, restored line on disk, stash list, unmerged index entries, and working tree state.

## What actually happened (observed 2026-12-22)
- Earlier attempts left extra `test1`/`test2` commits and a stash conflict; reset back to `015faea` (G05 endpoint) for a clean run.
- Added the `df -h` line to `incident-notes.md` as paused work and stashed it; tracked tree was clean apart from `?? scratch.txt`.
- Added `use systemctl status nginx for seeing it state` and committed only that line as `0bea344 added nginx status` (+1 line, `incident-notes.md` only).
- Popped the stash. Because both the hotfix and the stashed edit touched the end of the same file, Git reported a conflict (`UU incident-notes.md`, `git ls-files -u` showed 3 unmerged stages).
- Kept both note lines, removed the conflict markers, and staged the file to mark the conflict resolved. `git stash list` is empty; `incident-notes.md` has the staged `df -h` edit; `scratch.txt` stayed untracked.
- Final state: 1 hotfix commit above `015faea`, `systemctl status nginx` in `HEAD`, `df -h` restored but uncommitted, no unmerged entries, verifier 10 pass / 0 fail.

## What broke
- Stash pop conflicted with the new hotfix commit at the end of `incident-notes.md`: `git status --short` showed `UU incident-notes.md`, `git ls-files -u` showed 3 stages, and the file had `<<<<<<<`/`=======`/`>>>>>>>` markers.
- Fixed by keeping both lines, deleting the marker lines, and staging the file; `git stash list` was empty after pop.

## Verify
`./verify_lab.sh ~/labex-work/Git  ->  output/verify-2026-12-22.txt`
Raw check output: `output/checks-2026-12-22.txt`
Result: 10 pass, 0 fail (earlier failed runs are kept in the same dated file).

## Interview answers
1. The `df -h` edit was unfinished work and the hotfix was needed immediately, so committing `incident-notes.md` as-is would have leaked the unfinished line into the urgent commit. Stashing parks it while the tree is cleaned back to `HEAD`.
2. `pop` applies the stash and clears the stash entry; `apply` only applies, so you drop the entry manually. `stash` ignores untracked files by default, which is why `scratch.txt` stayed on disk untouched.
3. Both edits were added at the end of the same file (`incident-notes.md`), so Git's 3-way merge could not auto-place both. `git status --short` showed `UU` (unmerged on both sides), and `git ls-files -u` listed 3 stages of that one file: base, ours (hotfix commit), theirs (stash). A conflicted `pop` keeps `stash@{0}` until you drop it manually.

## Checklist
- [x] Checks written
- [x] Verifier passes all objectives
- [x] Dated output saved
- [x] Three questions answered
- [x] Redone alone
