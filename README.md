# SysAdmin & NOC Operations Lab

Hands-on Linux System Administration, NOC Triage, and Incident RCA lab built on a 2-node virtual testbed (**Rocky Linux 9.9** + **Kali Linux**).

## Topology
```text
[Kali Linux 192.168.116.129] --(SSH / curl / nmap)--> [Rocky Linux 9.9 192.168.116.133]
     (Audit & Control)                                  (Services / Logs / Monitoring)
```

## Proof & Verification
Every completed lab in `labs/` has only `README.md` and raw dated terminal output (or screenshots) in `output/`, plus real break/fix notes in `INCIDENT_NOTES.md` and `RUNBOOKS.md`.

**Zero-Script Proof Rule:** No `verify.sh`, `verify_lab.sh`, or `checks.txt` are generated. Only real commands executed by the trainee go into the repo.

(AI was used only to format notes; all commands, debugging, and solo redos were executed manually.)
