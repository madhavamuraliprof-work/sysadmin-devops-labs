# Lab G01: Day 1 - Create your first team notebook repo

Date: 2026-12-19   Distro: Kali Linux (VM)   Time taken: ~10 min

## Story / Ticket
Welcome to Northstar Logistics. Your manager wants a personal ops notebook in version control so your notes are tracked from day one.

## Objective
- Create a new Git repository for your notebook in your lab workspace.
- Configure a Git identity for this repository (name and email).
- Create a notebook file with initial content and record it in Git history.
- Leave the repository in a clean state with at least one commit on a branch.

## Checks written before verification
See `checks.txt` — read-only checks run against `~/labex-work/Git`.

## What I did
- Redid the lab in `~/labex-work/Git`.
- Created a Git repo there.
- Set a local identity for that repo.
- Created `note.txt` with a short note.
- Added and committed the note.
- Checked the branch, status, and log.

Real command output: `output/verify-2026-12-19.txt`

## What broke
On the first attempt (`~/labex-work/Task:1`), the local Git identity was missing at commit time. The commit used the global identity as committer, then the local identity was set later, so Author and Committer did not match. I removed that practice folder and redid the lab in `~/labex-work/Git`.

## What I'd check first next time
1. Set `user.name` and `user.email` before the first commit.
2. Check `git status`, `git log --oneline`, and `git log --pretty=fuller`.

## Verify
`./verify_lab.sh ~/labex-work/Git  ->  output/verify-script-2026-12-19.txt` (4 pass, 0 fail).

## Interview answers
1. Working folder = files I edit now. Staging area = files I picked for the next save. Commit = a saved snapshot in the local Git history.
2. Git stores name and email in the commit so you can see who made the change.
3. Check repo config (`.git/config`), global config (`~/.gitconfig`), and the commit with `git log --pretty=fuller`.

## Checklist
- [x] Checks written
- [x] Dated output saved
- [x] Three questions answered
- [x] Redone alone (trainee confirmed)
