# Lab G07: Mark a release point for the team

Date: 2026-12-22   Distro: Kali Linux (VM)

## Objective
- Create an annotated release tag on `master` (with message, tagger, and date).
- Create a lightweight tag on an earlier commit (no message/tagger object).
- Don't create new commits or disturb the G06 working state.

## Checks written before verification
See `checks.txt` — tag list and object types, tag targets, annotated tagger/date/message, commit count, and G06 working state.

## What actually happened (observed 2026-12-22)
- Created annotated tag `v1.0.0` on `HEAD` (`93e1656`, the G06 hotfix commit) with the message `hotfix`. `git cat-file -t v1.0.0` returned `tag`; tagger `Madhavamurali`, date `2026-12-22`.
- Created lightweight tag `v0.9.0` on `015faea` (G05 endpoint). `git cat-file -t v0.9.0` returned `commit`, and `v0.9.0^{commit}` resolved to `015faea`.
- No new commits: `rev-list --count 015faea..HEAD` stayed `1`.
- G06 working state intact: staged `df -h` line in `incident-notes.md`, `?? scratch.txt`, empty stash list.

## What broke
None reported. First verifier run (before creating tags) failed Objectives 1–5 as expected on the broken state; saved in `output/verify-2026-12-22.txt`.

## Verify
`./verify_lab.sh ~/labex-work/Git  ->  output/verify-2026-12-22.txt`
Raw check output: `output/checks-2026-12-22.txt`
Result: 9 pass, 0 fail.

## Interview answers
1. A lightweight tag is a ref storing a commit hash directly (`cat-file -t` → `commit`); an annotated tag is a ref to a tag object that stores the target commit plus tagger, date, and message (`cat-file -t` → `tag`).
2. Name/email come from the repo's local `user.name`/`user.email` config, and the date from the system clock at creation. They're frozen inside the tag object, so later config changes or new commits on `master` don't change the tag.
3. `v1.0.0^{commit}` peels the annotated tag object down the chain to the commit it points at, so you can compare `v1.0.0^{commit}` with `HEAD` (`93e1656`) and `v0.9.0^{commit}` with `015faea`.

## Checklist
- [x] Checks written
- [x] Verifier passes all objectives
- [x] Dated output saved
- [x] Three questions answered
- [x] Redone alone
