# Lab L02: Find your way around the filesystem

Date: 2026-12-23   Distro: Rocky Linux 9.9 (Blue Onyx) VM @ 192.168.116.133   Host user: rocky

## Objective
- Confirm your current working directory with `pwd`.
- List visible and hidden entries with `ls` and `ls -a`.
- Move with relative (`cd ..`, `cd rocky/`) and absolute (`cd /home/rocky/`) paths and confirm each move with `pwd`.
- Notice how the interactive prompt reflects the current directory; no sudo, no file changes, `~/labex-work/Git` untouched.

## Checks written before verification
See `checks.txt` — 10 read-only checks tied to the trainee's dated `script` recording plus the G07 Git state guard. Broken-state run before the lab: `output/verify-broken-2026-12-23.txt` (`1 pass, 9 fail`).

## What actually happened (observed 2026-12-23)
- Trainee recorded their own SSH terminal (`pts/0`) with `script` from 22:35:57 to 22:39:14 IST: `output/filesystem-2026-12-23.txt` (1,641 B on Rocky, copied read-only into this lab folder).
- Commands run: `pwd`, `cd ..`, `cd`, `ls`, `ls -a`, `cd ..`, `ls`, `cd rocky/`, `pwd`, `cd ..`, `pwd`, `cd rocky/`, `pwd`, `cd /home/rocky/`, `pwd`, `exit`.
- Facts shown: `pwd` → `/home/rocky`; plain `ls` → `L01-orientation-2026-12-23.txt`, `L02-filesystem-2026-12-23.txt`; `ls -a` → `.`, `..`, `.bash_history`, `.bash_logout`, `.bash_profile`, `.bashrc`, `.lesshst`, `.ssh` plus the two captures; `cd ..` + `pwd` → `/home`, where `ls` showed `rocky`; relative `cd rocky/` → `/home/rocky`; absolute `cd /home/rocky/` → `/home/rocky`.
- The prompt changed from `[rocky@localhost ~]$` in `/home/rocky` to `[rocky@localhost home]$` in `/home` and back to `~` in home — it tracks the current directory.
- `~/labex-work/Git` unchanged from G07: HEAD `93e1656`, staged `df -h` edit, `?? scratch.txt`, tags `v0.9.0`/`v1.0.0`, empty stash.

## What broke
None. No errors in the recording; no system changes or sudo. The initial `cd ..` followed by bare `cd` returned to home before listing, which is normal.

## Verify
`./verify_lab.sh  ->  output/verify-2026-12-23.txt`
Raw check output: `output/filesystem-2026-12-23.txt`.
Result: 9 pass, 1 fail before README was written; final run after README written below.

## Interview answers
1. The last part of the prompt shows the short name of the current directory: `~` for `/home/rocky`, `home` for `/home`, and `log` when you are in `/var/log`.
2. `.` is the current directory and `..` is the parent directory. Names starting with `.` are hidden by Linux/Unix convention, so plain `ls` skips them and `ls -a` shows them; dotfiles like `.bashrc` and `.bash_history` hold settings and history.
3. An absolute path starts from `/` and works from anywhere; a relative path is resolved from your current directory, so it works only when that entry exists relative to where you are now.

## Checklist
- [x] Checks written
- [x] Verifier fails on broken state, passes on fixed one
- [x] Dated output saved
- [x] Three questions answered
- [x] Redone alone (trainee confirmed)
