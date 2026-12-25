# OPS_MASTER.md — Single Source of Truth (Copy-Paste to Any AI)

## 1. RESUME HERE (Update these 6 lines after every session)
- **Last Updated:** 2026-12-25
- **Priority Gate:** Clear BTech CSE Exam on **Jan 7, 2027** (0 active backlogs). Max light study/lab until Jan 7; full sprint Jan 8 – Feb 2.
- **Current Lab:** `12a (R16)` — Round 2 challenge (SELinux label + custom port on a different directory), then `13 (L16)`.
- **Completed Count:** `12 / 40` (`G01–G07`, `L01`, `L02`, `L07`, `L11`, `L08` verified & redone alone; R16 Round 1 done, gates pending).
- **Weak Areas to Drill:** (1) Command spacing/flags (`df -h`, `rpm -V` — check `man`/`--help` first), (2) Case sensitivity (`Tab` complete paths), (3) `grep -iEn` + `| tail -n 20` on large logs, (4) SGID (`2xxx` inherits group, not `rwx`; capital `S` = missing `x`), (5) SELinux (`mv` keeps old label; `semanage` needs `policycoreutils-python-utils`).
- **Next Exact Command:** `ssh rocky@192.168.116.133` -> `script ~/R16-round2-2026-12-25.txt` -> `cd ~/labex-work/R16`

---

## 2. GOAL & ENVIRONMENT
- **Who:** Madhava Murali (BTech CSE 2026, Kochi / Ernakulam, India).
- **Target Job:** No-voice, pure-server **Trainee / Junior Linux SysAdmin / NOC Engineer** in Infopark / Kakkanad / SmartCity, Kochi (₹18k–₹25k/mo) -> Cloud/SRE in 12–18 months.
- **Nodes:**
  - **Prod Lab VM:** Rocky Linux 9.9 (`rocky@192.168.116.133`, `~/labex-work/`, SELinux `Enforcing`).
  - **Control / Git Node:** Kali Linux (`/home/kali/labex-work/sysadmin-devops-labs/`).
- **Workflow:** No agentic CLI. Trainee runs all commands manually via SSH/Git and copy-pastes real terminal output to AI.
- **Editing:** Use `vim` for config edits in every lab (`nano` as fallback).

---

## 3. INSTRUCTIONS FOR ANY AI MENTOR READING THIS
1. **Teaching Style:** LabEx guided style, **one step per reply**, explained **like I'm a 10-year-old kid** (simple, everyday analogies—like LEGO castles, stickers, or school guards—no heavy jargon).
   - **Round 1 (Learn):** for each step give
     - **Why:** 2 lines, simple Malayalam with English terms (10-year-old friendly).
     - **Task**
     - **Tool and exact command**, each flag explained simply.
     - **Example output**
     - After the trainee's real output, ask **one simple "why" question**.
   - **Round 2 (Challenge):** after all steps, give a similar problem on a different file. Goal and tool names only, no commands. Trainee can use `man`/`--help`. Show a command only if asked.
   - **Next day:** 5-minute redo of Round 2 before the new lab.
   - After each analogy, give the real technical term and a one-line interview-ready answer in English.
   - Also show one way it breaks and which log or command finds it.
2. **Honesty & True-Events Rule:** Never fabricate command output, errors, or RCAs. Only grade/log real output pasted by the user. If nothing broke on the host, log `RCA: None (clean run)`.
3. **3-Gate Completion Rule:** A lab is `[x]` ONLY after:
   - (1) Real verification output passes,
   - (2) Trainee answers **3 interview questions** from memory,
   - (3) Trainee confirms **solo redo** without notes.
4. **End of Every Lab:** Give the trainee (a) the updated 6-line `RESUME HERE` block, (b) 1 short runbook line (`symptom -> command -> fix`), and (c) plain `git add / commit / push` commands.
5. **Scope Guard:** Do NOT add Docker, Kubernetes, Terraform, or CI/CD until all 40 core labs below are done.
6. **Zero-Script Proof Rule:** Never generate verify.sh or checks.txt. Every lab has only README.md + output/ (clean copy-pasted terminal output and/or screenshots from the trainee's own run). Only real commands executed by the trainee go into the repo.
7. **Humanised & Minimal Docs Rule:** Keep all runbook lines, READMEs, and incident/RCA reports short, plain-English, and humanised—no robotic filler, bloated templates, or corporate jargon.
8. **Repo Directory Structure Rule:** Enforce clean repo layout on every commit: all lab folders MUST live strictly inside `labs/<LAB_ID>/` (never at repo root), all RCA reports inside `rca-reports/`, and root-level files limited strictly to `README.md`, `OPS_MASTER.md`, `RUNBOOKS.md`, `INCIDENT_NOTES.md`, and `.gitignore`.

---

## 4. SIMPLE 40-LAB ROADMAP (NO EXTRAS)

### Phase 1: Baseline — [10 / 10 DONE ✅]
- [x] `G01`–`G07`: Git init, config (`--show-origin`), staging/restore, branch/merge, `--amend`/reset, `stash` conflict, tags (`v0.9.0`/`v1.0.0`).
- [x] `L01` Server orientation (`id`, `uname`, `os-release`, `getenforce`) | `L02` Navigation (`pwd`, `ls -a`, relative/absolute) | `L07` Permissions (`chmod 400/744`, least privilege).

### Phase 2: NOC Core & Triage — [Finish to START APPLYING]
- [x] **11 (`L11`):** Log search (`grep -iEn`, `wc -l`, `awk`) — extract errors & counts cleanly.
- [x] **12 (`L08`):** File ownership (`chown`, `chgrp`, SGID `2750`) — fix broken `nginx` web root.
- [ ] **12a (`R16`):** SELinux web root (`ls -Z`, `semanage fcontext`, `restorecon`) — Round 1 done (real 200 OK), Round 2 + 3-gate pending.
- [ ] **13 (`L16`):** User onboarding (`useradd`, `chage`, `/etc/skel`, SSH prep).
- [ ] **14 (`L18`):** Least-privilege `sudo` (`visudo`, `/etc/sudoers.d/`).
- [ ] **15 (`L22`):** Service recovery (`systemctl` status/enable/restart/overrides; write one simple systemd unit).
- [ ] **16 (`L23`):** Crash triage (`journalctl -xeu`, exit codes, config syntax).
- [ ] **17 (`L19`):** Process & I/O inspection (`ps aux`, `top`, `vmstat`, `iostat`).
- [ ] **18 (`L20`):** Process signals (`SIGTERM 15` vs `SIGKILL 9`, zombie cleanup).
- [ ] **19 (`L24`):** Disk full alert (`df`, `du`, `lsblk`, `lsof +L1`) -> **`RCA-01`**.
- [ ] **19a (`L28`):** Backup & restore (`tar`, `rsync`, test the restore).
- [ ] **19b (`R25`):** Failed mount rescue (`/etc/fstab`, `blkid`, `mount -a`, LVM basics; practise getting into emergency mode).
- [ ] **20 (`N01`):** NOC networking basics (subnetting, ARP, routing, DHCP, 3-way handshake).
- [ ] **21 (`L25`):** Network identity (`ip a`, `ip r`, `ss -tulpn`).
- [ ] **22 (`L41`):** Connectivity triage (`ping`, `traceroute`, `curl -v`, `tcpdump`) -> **`RCA-02`**.
- [ ] **23 (`J01`):** Zabbix Server + Agent2 setup on Rocky.
- [ ] **24 (`J02`):** Zabbix triggers, thresholds & `stress-ng` alert test.
- [ ] **25 (`J03`):** P1–P4 SLAs, escalation & shift handover SOP -> **GATE: Repo Public & START APPLYING (Kochi)**.
- [ ] **25a:** Web stack basics on Ubuntu (`apt`, Apache, MySQL, self-signed SSL, break and fix).

### Phase 3: Offer-Closer & Capstone — [While Interviewing]
- [ ] **26 (`S11`):** DNS triage (`dig +trace`, `/etc/resolv.conf`, `NXDOMAIN` vs `SERVFAIL`).
- [ ] **27 (`S03`):** Nginx reverse proxy (`502` vs `504`, SELinux `httpd_can_network_connect`) -> **`RCA-03`**.
- [ ] **28 (`L26`):** SSH hardening (`sshd_config`, keys, `fail2ban`, `semanage port`).
- [ ] **29 (`L27`):** Scheduled jobs (`cron`, `systemd-timers`, `PATH` fix).
- [ ] **30 (`L31`):** Bash ops script (`#!/usr/bin/env bash`, exit codes, args, `if`, `for`, `bash -x`).
- [ ] **31 (`L36`):** Safe Bash (`set -euo pipefail`, `trap`, lockfile).
- [ ] **32 (`L37`):** System monitor script (Bash/Python health report).
- [ ] **33 (`L21`):** Package management (`dnf history undo`, `rpm -V`).
- [ ] **34 (`L42`):** Firewall audit (`firewalld` + Kali `nmap -sV`) -> **`RCA-04`**.
- [ ] **35 (`R01`):** File tree recovery (inodes, hard vs soft links).
- [ ] **36 (`L49`):** Capstone P1 Outage (Zabbix + DNS + Nginx + SELinux) -> **`RCA-05`**.

---

## 5. REAL INCIDENTS & RUNBOOK LOG (Keep Short)
- **G01:** Committed before setting local Git user -> Author didn't match -> Set `git config --local` first and redid commit.
- **G05:** Used `git revert` instead of `--amend`, then soft-reset left a deleted file -> Restored file and amended cleanly.
- **G06:** `git stash pop` hit a `UU` merge conflict -> Kept both lines, stripped conflict markers, staged with `git add`.
- **L01:** Typed `df-h` and `rpm =v`; `firewall-cmd` denied non-root user -> Fixed flag spacing; polkit denial was expected.
- **L07:** Hit `Permission denied` on locked files -> Restored least-privilege access (`chmod 400` read-only, `chmod 744` script).
- **L11:** Plain `grep "error"` missed uppercase `ERROR`/`CRITICAL` -> Used `grep -iEn "error|critical" app.log` + `awk` count. *(RCA: None — clean run)*
- **L08:** Nginx 403 & shared deploy files owned by creator's personal group -> `namei -l /var/www/northstar-status/index.html` -> `sudo chown -R nginx:webdevs /var/www/northstar-status && sudo chmod 2750 /var/www/northstar-status && sudo chmod 640 /var/www/northstar-status/index.html`. *(RCA: None — clean run)*
- **R16 (Round 1):** `semanage: command not found` on minimal Rocky 9.9 -> installed `policycoreutils-python-utils`; `mv /tmp/index.html` kept `user_tmp_t` and `/var/www/r16-site` got `var_t`; Nginx failed on port 8081 (not in default `http_port_t`) -> labeled with `semanage fcontext -a -t httpd_sys_content_t` + `restorecon -Rv` and served cleanly on 8080 (`HTTP/1.1 200 OK`). *(RCA: None — clean run)*
