# INCIDENT_NOTES

Short RCAs (root cause analysis) for break/fix drills you actually ran.
Add an entry only after the drill is completed.

## Entries

### G01 Git identity mismatch after first commit
- Date: 2026-12-19
- Symptom: First practice repo showed Author `Madhavamurali <madhav-prof@gmail.com>` but Committer `madhavamuraliprof <madhavamuraliprof@gmail.com>` in `git log --pretty=fuller`. Local repo identity was missing at the first verify.
- Impact: Commit metadata was confusing and did not match the final expected identity for the repo.
- Timeline: Created first practice repo in `~/labex-work/Task:1`; wrote note; committed; verify showed local `user.name`/`user.email` missing; checked `git log --pretty=fuller`; removed the practice folder; redid G01 in `~/labex-work/Git`.
- Root cause: Local Git identity for the repo was configured after the commit/metadata was already recorded.
- Fix: Removed the bad practice repo and redid G01 from the objective with local identity set before commit. No history rewrite was used.
- Verification: `labs/G01-first-git/output/verify-2026-12-19.txt` and `labs/G01-first-git/output/verify-script-2026-12-19.txt`; final result 4 pass, 0 fail.
- What I'd check first next time: Set `user.name` and `user.email` before the first commit; then check `git status`, `git log --oneline`, and `git log --pretty=fuller`.
- Source lab: G01

### G05 Reverted and amended the wrong commit
- Date: 2026-12-22
- Symptom: the earlier check output showed 3 commits since `cc94e78`, `HEAD: files=[incident-notes.md] +0`, and `missing: new journalctl line`.
- Impact: The new log-check line was deleted from `incident-notes.md` and the commit count was wrong for the amend objective.
- Timeline: Made two atomic commits (`a4d5e9d`, `42905da`); reverted `42905da` (`c8ab6c4`) and amended the revert (`e59a4eb`); verify failed; soft-reset to `42905da`; `git status --short` still showed `M incident-notes.md` and the line was gone on disk.
- Root cause: Used `revert` + `amend` on the new commit at `HEAD` instead of amending only the message of the logs commit; the soft-reset then left the revert's deletion in the working tree.
- Fix: Restored `incident-notes.md` from `HEAD`, then amended `42905da` in place to `015faea` with a clear message.
- Verification: `labs/G05-clean-up-commit-history/output/verify-2026-12-22.txt`; final result 9 pass, 0 fail.
- What I'd check first next time: `git log --oneline -4`, `git status --short`, and `cat incident-notes.md` before and after any history change; with nothing staged, `--amend` on the right `HEAD` changes only the message.
- Source lab: G05

### G06 Stash pop conflict on incident notes
- Date: 2026-12-22
- Symptom: `git status --short` showed `UU incident-notes.md`, `git ls-files -u` showed 3 unmerged stages, and the file had `<<<<<<<`/`=======`/`>>>>>>>` markers.
- Impact: The paused `df -h` edit could not be restored cleanly after the hotfix commit; verify failed Objectives 5 and 7a.
- Timeline: Stashed the `df -h` edit; committed the `systemctl status nginx` hotfix as `0bea344`; popped the stash and hit a conflict at the end of `incident-notes.md`.
- Root cause: Both the hotfix and the stashed edit added lines at the end of the same file, so Git's 3-way merge could not auto-merge them.
- Fix: Kept both note lines, deleted the conflict markers, and staged `incident-notes.md` to clear the unmerged index entries.
- Verification: `labs/G06-pause-work-for-hotfix/output/verify-2026-12-22.txt`; final result 10 pass, 0 fail.
- What I'd check first next time: `git status --short`, `git ls-files -u`, `git stash list`, and `cat incident-notes.md` right after popping; if a conflict appears, keep both lines and stage the file.
- Source lab: G06

## Template
### <Incident title>
- Date:
- Symptom:
- Impact:
- Timeline:
- Root cause:
- Fix:
- Verification:
- What I'd check first next time:
- Source lab: Gxx / Lxx / Dxx
