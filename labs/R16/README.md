# R16 — SELinux Web Root

**Ticket:** Northstar Logistics `#1116` (status site 403 under Enforcing SELinux)  
**Host:** Rocky Linux 9.9 (`192.168.116.133`, SELinux `Enforcing`)  
**RCA:** None (clean run)

## What Happened
`mv /tmp/index.html` kept the `user_tmp_t` label and `/var/www/r16-site` had `var_t`, so nginx could not serve the page even with correct Unix ownership. Minimal Rocky 9.9 also had no `semanage` command.

## Fix (real commands from the run)
- `sudo dnf install -y policycoreutils-python-utils` — adds `semanage`.
- `sudo semanage fcontext -a -t httpd_sys_content_t "/var/www/r16-site(/.*)?"` — saved the label rule (`sudo semanage fcontext -l -C` listed it).
- `sudo restorecon -Rv /var/www/r16-site` — relabeled dir and file to `unconfined_u:object_r:httpd_sys_content_t:s0`.
- `curl -i http://localhost:8080/` -> `HTTP/1.1 200 OK`, body `R16 SELinux Test`.

## Quick Takeaway
`mv` carries the old SELinux label along. An fcontext rule only stores the policy — `restorecon` is what actually relabels the files. A custom port like 8081 also needs `semanage port -a -t http_port_t -p tcp <port>` or nginx cannot bind.

**Proof:** `output/R16-selinux-webroot-2026-12-25.txt` (raw `script` capture from the trainee's run).
