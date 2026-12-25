# OPS_MASTER.md — Single Source of Truth (Copy-Paste to Any AI)

## 1. RESUME HERE (Update these 6 lines after every session)
- **Last Updated:** 2026-12-25
- **Priority Gate:** Clear BTech CSE Exam on **Jan 7, 2027** (0 active backlogs). Max light study/lab until Jan 7; full sprint Jan 8 – Feb 2.
- **Current Lab:** `L11` — Search logs for errors (In Progress: Rocky `~/labex-work/L11/` has `app.log`; needs fresh `2026-12-25` recording, 3 Qs, solo redo, commit).
- **Completed Count:** `10 / 36` (`G01–G07`, `L01`, `L02`, `L07` verified & redone alone).
- **Weak Areas to Drill:** (1) Command spacing/flags (`df -h`, `rpm -V` — check `man`/`--help` first), (2) Case sensitivity (`Tab` complete paths like `L11`), (3) `grep -iEn` flags, (4) Clean `git status` before starting next lab.
- **Next Exact Command:** `ssh rocky@192.168.116.133` -> `script ~/L11-logs-2026-12-25.txt` -> `cd ~/labex-work/L11`

---

## 2. GOAL & ENVIRONMENT
- **Who:** Madhava Murali (BTech CSE 2026, Kochi / Ernakulam, India).
- **Target Job:** No-voice, pure-server **Trainee / Junior Linux SysAdmin / NOC Engineer** in Infopark / Kakkanad / SmartCity, Kochi (₹18k–₹25k/mo) -> Cloud/SRE in 12–18 months.
- **Nodes:**
  - **Prod Lab VM:** Rocky Linux 9.9 (`rocky@192.168.116.133`, `~/labex-work/`, SELinux `Enforcing`).
  - **Control / Git Node:** Kali Linux (`/home/kali/labex-work/sysadmin-devops-labs/`).
- **Workflow:** No agentic CLI. Trainee runs all commands manually via SSH/Git and copy-pastes real terminal output to AI.

---

## 3. INSTRUCTIONS FOR ANY AI MENTOR READING THIS
1. **Teaching Style:** Teach **1 lab at a time** in **LabEx Guided Lab style**:
   - Short Northstar Logistics ticket intro -> Step-by-step tasks -> Exact commands & clearly labeled *Example output* -> Key things to remember.
   - Give hints only if asked (one short hint at a time).
2. **Honesty & True-Events Rule:** Never fabricate command output, errors, or RCAs. Only grade/log real output pasted by the user. If nothing broke on the host, log `RCA: None (clean run)`.
3. **3-Gate Completion Rule:** A lab is `[x]` ONLY after:
   - (1) Real verification output passes,
   - (2) Trainee answers **3 interview questions** from memory,
   - (3) Trainee confirms **solo redo** without notes.
4. **End of Every Lab:** Give the trainee (a) the updated 6-line `RESUME HERE` block, (b) 1 short runbook line (`symptom -> command -> fix`), and (c) plain `git add / commit / push` commands.
5. **Scope Guard:** Do NOT add Docker, Kubernetes, Terraform, or CI/CD until all 36 core labs below are done.
6. **Zero-Script Proof Rule:** Never generate verify.sh or checks.txt. Every lab has only README.md + output/ (clean copy-pasted terminal output and/or screenshots from the trainee's own run). Only real commands executed by the trainee go into the repo.

---

## 4. SIMPLE 36-LAB ROADMAP (NO EXTRAS)

### Phase 1: Baseline — [10 / 10 DONE ✅]
- [x] `G01`–`G07`: Git init, config (`--show-origin`), staging/restore, branch/merge, `--amend`/reset, `stash` conflict, tags (`v0.9.0`/`v1.0.0`).
- [x] `L01` Server orientation (`id`, `uname`, `os-release`, `getenforce`) | `L02` Navigation (`pwd`, `ls -a`, relative/absolute) | `L07` Permissions (`chmod 400/744`, least privilege).

### Phase 2: NOC Core & Triage — [Finish to START APPLYING]
- [~] **11 (`L11`):** Log search (`grep -iEn`, `wc -l`, `awk`) — extract errors & counts cleanly.
- [ ] **12 (`L08`):** File ownership (`chown`, `chgrp`, SGID `2750`) — fix broken `nginx` web root.
- [ ] **13 (`L16`):** User onboarding (`useradd`, `chage`, `/etc/skel`, SSH prep).
- [ ] **14 (`L18`):** Least-privilege `sudo` (`visudo`, `/etc/sudoers.d/`).
- [ ] **15 (`L22`):** Service recovery (`systemctl` status/enable/restart/overrides).
- [ ] **16 (`L23`):** Crash triage (`journalctl -xeu`, exit codes, config syntax).
- [ ] **17 (`L19`):** Process & I/O inspection (`ps aux`, `top`, `vmstat`, `iostat`).
- [ ] **18 (`L20`):** Process signals (`SIGTERM 15` vs `SIGKILL 9`, zombie cleanup).
- [ ] **19 (`L24`):** Disk full alert (`df`, `du`, `lsblk`, `lsof +L1`) -> **`RCA-01`**.
- [ ] **20 (`N01`):** NOC networking basics (subnetting, ARP, routing, DHCP, 3-way handshake).
- [ ] **21 (`L25`):** Network identity (`ip a`, `ip r`, `ss -tulpn`).
- [ ] **22 (`L41`):** Connectivity triage (`ping`, `traceroute`, `curl -v`, `tcpdump`) -> **`RCA-02`**.
- [ ] **23 (`J01`):** Zabbix Server + Agent2 setup on Rocky.
- [ ] **24 (`J02`):** Zabbix triggers, thresholds & `stress-ng` alert test.
- [ ] **25 (`J03`):** P1–P4 SLAs, escalation & shift handover SOP -> **GATE: Repo Public & START APPLYING (Kochi)**.

### Phase 3: Offer-Closer & Capstone — [While Interviewing]
- [ ] **26 (`S11`):** DNS triage (`dig +trace`, `/etc/resolv.conf`, `NXDOMAIN` vs `SERVFAIL`).
- [ ] **27 (`S03`):** Nginx reverse proxy (`502` vs `504`, SELinux `httpd_can_network_connect`) -> **`RCA-03`**.
- [ ] **28 (`L26`):** SSH hardening (`sshd_config`, keys, `fail2ban`, `semanage port`).
- [ ] **29 (`L27`):** Scheduled jobs (`cron`, `systemd-timers`, `PATH` fix).
- [ ] **30 (`L31`):** Bash ops script (`#!/usr/bin/env bash`, exit codes, args).
- [ ] **31 (`L36`):** Safe Bash (`set -euo pipefail`, `trap`, lockfile).
- [ ] **32 (`L37`):** System monitor script (Bash/Python health report).
- [ ] **33 (`L21`):** Package management (`dnf history undo`, `rpm -V`).
- [ ] **34 (`L42`):** Firewall audit (`firewalld` + Kali `nmap -sV`) -> **`RCA-04`**.
- [ ] **35 (`R01`):** File tree recovery (inodes, hard vs soft links).
- [ ] **36 (`L49`):** Capstone P1 Outage (Zabbix + DNS + Nginx + SELinux) -> **`RCA-05`**.

---

## 5. REAL INCIDENTS & RUNBOOK LOG (Keep Short)
- **G01:** Local identity set after commit -> Author/Committer mismatch -> Redid with `git config --local` first.
- **G05:** Reverted instead of amending -> Soft reset left deletion -> `git restore` + `--amend`.
- **G06:** `git stash pop` `UU` conflict -> Kept both lines, removed markers, `git add`.
- **L01:** `df-h` / `rpm =v` typos + `firewall-cmd` non-root polkit denial (expected).
- **L07:** Intentional `Permission denied` fixed via `chmod u+r` (400) / `chmod u+x` (744).
- **L11 (in progress):** `cd l11` case error; `grep error` missed `ERROR`/`CRITICAL` -> use `grep -iEn`.
