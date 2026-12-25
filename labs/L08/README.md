# L08 — Web Root Ownership & SGID

**Ticket:** Northstar Logistics `#1108` (status page 403 after deploy)  
**Host:** Rocky Linux 9.9 (`192.168.116.133`)  
**RCA:** None (clean run)

## What Happened
The new `/var/www/northstar-status` directory was `root:root 700` with a `600` index file, so nginx and the `webdevs` deploy group could not read it. `namei -l` pinpointed the blocked directory.

## Fix (real commands from the run)
- `sudo chown -R nginx /var/www/northstar-status` and `sudo chgrp -R webdevs /var/www/northstar-status` — set owner to nginx, group to `webdevs`.
- `sudo chmod 2750 /var/www/northstar-status` — SGID so new deploy files inherit `webdevs`; `ls -ld` showed `drwxr-s---. 2 nginx webdevs`.
- `sudo chmod 640 /var/www/northstar-status/index.html` — nginx can read, group can read, others blocked; `sudo ls -l` showed `-rw-r-----. 1 nginx webdevs`.

## Quick Takeaway
Use `namei -l` to walk every directory on the path before guessing. `2750` inherits the group for files created later; a capital `S` means the group execute bit is missing.

**Proof:** `output/L08-ownership-2026-12-25.txt` (raw `script` capture from the trainee's run; ends at the `sudo touch` SGID inheritance check).
