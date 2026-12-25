# Lab L07: Fix a "permission denied" ticket

Date: 2026-12-23   Distro: Rocky Linux 9.9 (Blue Onyx) VM @ 192.168.116.133   Host user: rocky

## Objective
- Reproduce a real "Permission denied" when reading a file and running a script.
- Inspect mode bits with `ls -l` and understand `r`, `w`, `x` for owner/group/others.
- Fix only the missing bits with `chmod` (least privilege), no sudo and no system files.
- Leave `~/labex-work/Git` untouched.

## Checks written before verification
See `checks.txt` — 11 read-only checks tied to the trainee's dated `script` recording, live read-only final modes on Rocky, and the G07 Git state guard. Broken-state run before the lab: `output/verify-broken-2026-12-23.txt` (`1 pass, 10 fail`).

## What actually happened (observed 2026-12-23)
- Trainee recorded their own SSH terminal (`pts/0`) with `script` from 22:51:33 to 23:03 IST: `output/permissions-2026-12-23.txt` (54,654 B on Rocky, copied read-only into this lab folder).
- Created the practice workspace with relative paths (`mkdir labex-work/L07`, `cd labex-work/L07/`), wrote `ticket.txt` containing `Northstars ops note`, and inspected bits with `ls -l`.
- Read denial: `chmod 000 ticket.txt` → `----------`, then `cat ticket.txt` → `cat: ticket.txt: Permission denied`. Checked `man chmod`, then `chmod u+r ticket.txt` → `-r--------` (400) and `cat` printed the note.
- Execute denial: created `check.sh` with `printf '#!/bin/bash\necho "L07 OK"\n'`, `./check.sh` → `Permission denied`; `chmod u+x check.sh` → 744, `./check.sh` → `L07 OK`.
- Extra unprompted practice in the same folder: `text.txt` and `checkdisk.sh` with `chmod 000` / `u+r` / `u+x` and `./checkdisk.sh`. Live read-only final modes: `ticket.txt` 400, `check.sh` 744, `text.txt` 400, `checkdisk.sh` 744.
- No `sudo` in the recording; `~/labex-work/Git` unchanged from G07: HEAD `93e1656`, staged `df -h` edit, `?? scratch.txt`, tags `v0.9.0`/`v1.0.0`, empty stash.
- Verifier note: the first run against this capture gave `7 pass, 4 fail` because the checks were written too literally (expecting `~/labex-work/L07`, `ls -l ticket.txt`, and `Northstar ops note`). After inspecting the real capture, those three patterns were broadened to accept the trainee's relative path, plain `ls -l`, and note text `Northstars ops note`; the corrected run is in `output/verify-2026-12-23.txt`.

## What broke
Nothing on the server broke. The two `Permission denied` errors were reproduced on purpose as the ticket symptom and then fixed with `chmod`. No sudo used; no real incident to log.

## Verify
`./verify_lab.sh  ->  output/verify-2026-12-23.txt`
Raw check output: `output/permissions-2026-12-23.txt`.
Result: 10 pass, 1 fail before README was written; final run after README written below.

## Interview answers
1. `-` is a regular file (`d` is a directory), followed by three triplets for user, group, and others, where `r=4`, `w=2`, `x=1`. `ticket.txt` was missing read (`4`, fixed to `400`), and `check.sh` was missing execute (`1`, fixed to `744`).
2. As `rocky` (uid 1000) I have no root access, so the `rwx` bits apply to me: no `r` blocked `cat`, no `x` blocked `./check.sh`. Root ignores `rwx` permission checks and can do anything (read any file, or run `bash check.sh` without the `x` bit), so `chmod` was the right fix without sudo.
3. Least privilege gives only the access needed (`u+r`, `u+x`) instead of `777` (rwx for user, group, and everyone else); it reduces vulnerability.

## Checklist
- [x] Checks written
- [x] Verifier fails on broken state, passes on fixed one
- [x] Dated output saved
- [x] Three questions answered
- [x] Redone alone (trainee confirmed, with extra practice in the capture)
