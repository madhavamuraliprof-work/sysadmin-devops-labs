# SysAdmin & NOC Operations Lab

I built this hands-on Linux System Administration, NOC Triage, and Incident RCA lab on a 2-node virtual testbed (**Rocky Linux 9.9** + **Kali Linux**).

## Topology
```text
[Kali Linux 192.168.116.129] --(SSH / curl / nmap)--> [Rocky Linux 9.9 192.168.116.133]
     (Audit & Control)                                  (Services / Logs / Monitoring)
```

## Proof & Verification
Each completed lab in `labs/` has only `README.md` and raw dated terminal output (or screenshots) in `output/`, plus my real break/fix notes in `INCIDENT_NOTES.md` and `RUNBOOKS.md`.

**Zero-Script Proof Rule:** I don't generate `verify.sh`, `verify_lab.sh`, or `checks.txt`. Only real commands I ran go into the repo.

(I used AI only to format notes; I ran all commands, debugging, and solo redos myself.)
