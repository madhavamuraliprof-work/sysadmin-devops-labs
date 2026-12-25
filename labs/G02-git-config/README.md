# Lab G02: Set your identity on the team workstation

Date: 2026-12-20   Distro: Kali Linux (VM)   Time taken: ~15 min

## Objective
- Identify the Git identity (name/email) used by a practice repo.
- Find out which config source provides those values (local repo vs wider/global config).
- Make sure the practice repo has the correct identity for this lab.
- Leave the repo in a clean state and be ready to explain local vs global config.

## My checks written before starting
- `git -C ~/labex-work/Git config --local --get user.name`
- `git -C ~/labex-work/Git config --local --get user.email`
- `git -C ~/labex-work/Git config --list --show-origin | grep user.`
- `git config --global --get user.name`
- `git config --global --get user.email`
- `git -C ~/labex-work/Git status --short`

## What I did
- Inspected the practice repo `~/labex-work/Git`.
- Checked local and global Git identity values.
- Checked where identity comes from using `--show-origin`.
- Confirmed the repo uses a local identity (overriding global for this repo).
- Confirmed the repo is clean.

## What broke
None.

## What I'd check first next time
1. `git config --local --get user.name` and `git config --local --get user.email`
2. `git config --list --show-origin | grep user.`

## Verify
`./verify_lab.sh ~/labex-work/Git  ->  output/verify-2026-12-20.txt`
Script result on the fixed repo: `output/verify-script-2026-12-20.txt` (4 pass, 0 fail).
Broken-state check on 2026-12-22: a disposable copy of the practice repo with local `user.name`/`user.email` unset gave `output/verify-broken-2026-12-22.txt` (2 pass, 2 fail — Objectives 2 and 3 fail as expected). The copy was removed afterward.

## Interview answers
1. `~/.gitconfig` is global (default for all repos for this user). `.git/config` is local (only this repo). Local wins when both are set.
2. Use `git config --list --show-origin` to show where each setting comes from.
3. Use local identity when one repo needs a different name/email than your normal global default (example: work vs personal repo).

## Checklist
- [x] Checks written before starting
- [x] Verifier fails on broken state, passes on fixed one
- [x] Dated output saved
- [x] AI second-check run (read-only), findings confirmed by me
- [x] Redone alone
- [x] Three questions answered out loud
