# Lab L01: Log into a server and get oriented

Date: 2026-12-23   Distro: Rocky Linux 9.9 (Blue Onyx) VM @ 192.168.116.133   Host user: rocky

## Objective
- Confirm identity, host, OS/kernel, location, and time on the Rocky server.
- Read the interactive shell prompt and command syntax.
- Use built-in help instead of guessing flags, and read a real error message.
- Note read-only RHEL/RHCSA facts (RPM tools, SELinux mode) without changing the system or using sudo.

## Checks written before verification
See `checks.txt` — live read-only checks over SSH, plus the trainee's dated `script` recordings and the G07 Git state guard.

## What actually happened (observed 2026-12-23)
- Trainee recorded their own SSH terminal (`pts/0`) with `script` in two dated captures:
  - `output/orientation-2026-12-23.txt` (main session, 21:53 IST, 103 KB)
  - `output/orientation-selinux-2026-12-23.txt` (short add-on, 21:54:50–21:55:24 IST, 357 B)
- Commands in the main session: `id`, `pwd`, `ls`, `uname -a`, `uptime`, `cat /etc/os-release`, `date`, `man date`, `df-h`, `du-h`, `man dnf`, `dnf --version`, `rpm -v`, `firewall-cmd` variants, `exit`. Add-on: `getenforce` → `Enforcing`, `exit`.
- Facts shown: `rocky` uid 1000, `/home/rocky`, `localhost.localdomain`, Rocky Linux 9.9 (Blue Onyx), kernel `5.14.0-741.22.1.el9_9.x86_64`, date `2026-12-23`, prompt `[rocky@localhost ~]$` (`PS1=[[\u@\h \W]\$ ]`), `dnf`/`rpm` present, SELinux `Enforcing`, firewalld state denied by polkit (`Not Authorized(uid)` / `Authorization failed`) as `rocky` — no sudo used.
- Real errors in the raw output: `df-h` and `du-h` gave `command not found`; `firewall-cmd` gave `Authorization failed` (polkit, not root). `man date` and `man dnf` were used for built-in help.
- Evidence provenance: `script` without `-a` in the add-on overwrote the Rocky-side `~/L01-orientation-2026-12-23.txt`, but coach had already copied the main 103 KB capture into this lab folder, so both real captures are kept dated and unedited. Earlier attempt kept as `output/orientation-attempt1-2026-12-23.txt` (6 pass, 3 fail); trainee's flushed SSH command history is in `output/terminal-history-2026-12-23.txt`; coach's separate read-only SSH checks are in `output/checks-2026-12-23.txt` (supporting context, not proof of the trainee's run).
- `~/labex-work/Git` unchanged from G07: HEAD `93e1656`, staged `df -h` edit, `?? scratch.txt`, tags `v0.9.0`/`v1.0.0`, empty stash.

## What broke
Nothing on the server broke. Real errors were typos (`df-h`, `du-h`, `rpm =v`) and polkit `Authorization failed` on `firewall-cmd --state` as unprivileged `rocky` — both read as expected, no sudo used. Broken-state verifier run before the trainee's recording: `2 pass, 7 fail` (`output/verify-broken-2026-12-23.txt`); first attempt `6 pass, 3 fail`; second attempt `8 pass, 1 fail` (missing SELinux mode); all saved raw in `output/verify-2026-12-23.txt`.

## Verify
`./verify_lab.sh  ->  output/verify-2026-12-23.txt`
Raw check output: `output/checks-2026-12-23.txt`; trainee's recordings: `output/orientation-2026-12-23.txt`, `output/orientation-selinux-2026-12-23.txt`.
Result: 9 pass, 0 fail (from the trainee's own recorded sessions).

## Interview answers
1. `~` means home, `$` means normal user; `[rocky@localhost ~]$` shows user@host and the current folder, while root's prompt ends in `#`.
2. `--help`/`man` gives the exact options and usage without errors, so you don't guess flags like `df-h`/`du-h` and hit `command not found`.
3. `firewall-cmd` needs root privilege (polkit denied uid 1000 with `Not Authorized(uid)`), while `getenforce` is a safe read-only check any user can run. Follow least privilege — only use root/sudo when it is actually needed.

## Checklist
- [x] Checks written
- [x] Verifier fails on broken state, passes on fixed one
- [x] Dated output saved
- [x] Three questions answered
- [x] Redone alone (trainee reports 2 extra redos before the recorded runs, unrecorded)
