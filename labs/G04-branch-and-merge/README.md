# Lab G04: Work on a fix without breaking main

Date: 2026-12-21   Distro: Kali Linux (VM)   Time taken: ~15 min

## Objective
- Create a branch, make a change there, and merge it back to `master`.
- Keep `master` clean while the fix is in progress.
- Show you can tell which branch you're on and what each branch contains.

## Checks written before verification
See `checks.txt` — branch state, merge ancestry, note content, and working tree.

## What actually happened (observed 2026-12-21)
- Created `fix-incident-note` and committed the added follow-up line there as `0f9dfc5`.
- While on `master`, `incident-notes.md` was not visible because that file had never been committed on `master` — it only existed in the fix branch's commit.
- Merged the fix branch back into `master`; both branches now point at `0f9dfc5`.
- `incident-notes.md` is back on `master` with 3 lines, including `use uname -a for kernel and distro details`.
- `scratch.txt` remains untracked.

## What broke
None reported. The "missing note" on `master` was expected behavior: the file was committed on the fix branch, not on `master` yet.

## Verify
`./verify_lab.sh ~/labex-work/Git  ->  output/verify-script-2026-12-21.txt`
Raw check output: `output/verify-2026-12-21.txt`
Result: 8 pass, 0 fail.

## Interview answers
1. `incident-notes.md` was staged but never committed on `master`. When I committed on `fix-incident-note`, that staged change went into the fix branch's commit `0f9dfc5`, so `master` at `9ca826c` had no copy of the file. Merging the fix branch made it visible on `master`.
2. `git merge-base --is-ancestor fix-incident-note master` exits `0` when the fix branch's commit is in `master`'s history. It is a definitive yes/no, so it proves the merge landed even when `git log` is hard to read or histories diverge.
3. `scratch.txt` was untracked — visible to Git as `??`, but not part of any commit. Branches and merges only carry committed content, so it stayed in the working directory untouched. If I had staged and committed it on `fix-incident-note`, it would have come into `master` with the merge.

## Checklist
- [x] Checks written
- [x] Verifier passes all objectives
- [x] Dated output saved
- [x] Redone alone
- [x] Three questions answered
