# RUNBOOKS

Short "If X breaks, check Y" entries from labs you actually ran.
Add an entry only after you completed the lab and can repeat it without help.

## Entries

### Git Author/Committer does not match the expected identity
- Check: `git config --local --get user.name`, `git config --local --get user.email`, and `git log -1 --pretty=fuller`
- Confirm: compare Author and Committer in the commit with the identity you expected for this repo
- Fix: if the identity was set after committing in a practice lab, redo the lab from the objective with the identity set before the first commit; do not rewrite history unless the lab specifically asks for it
- Verify: clean `git status`, correct `git log --oneline`, clear Author/Committer in `git log --pretty=fuller`, verifier `[PASS]`
- Source lab: G01

### Commit message needs fixing without adding a commit
- Check: `git status --short`, `git log --oneline -4`, and `cat <file>` to confirm the intended content is in `HEAD` and the working tree is clean
- Confirm: the commit whose message is wrong is `HEAD`, and commit count is what you expect
- Fix: with nothing staged, use `git commit --amend` on `HEAD` to edit only the message; if an unwanted `revert` commit is on top, move the branch back to the commit before it with `git reset` and restore the file from `HEAD` if the deletion is still in the working tree
- Verify: `git log --oneline -4` (same commit count), `git status --short` (only untracked throwaway files), file contents intact, verifier `[PASS]`
- Source lab: G05

### Stash pop leaves a conflict (UU) in a note/config file
- Check: `git status --short`, `git ls-files -u`, `git stash list`, and `cat <file>`
- Confirm: both the hotfix line and the stashed line are needed, and conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`) are present
- Fix: keep both lines, remove the marker lines, then stage the file so the unmerged index entries clear; a clean `pop` removes `stash@{0}`, but a conflicted `pop` keeps it so the work isn't lost — drop it manually after resolving
- Verify: no unmerged entries, no conflict markers, `git stash list` empty, untracked throwaway files untouched, verifier `[PASS]`
- Source lab: G06

### Permission denied on a file or script (L07)
- Check: `ls -l <file>` to read the mode bits (`-` is a file, `d` is a directory, then user/group/other triplets; `r=4`, `w=2`, `x=1`)
- Confirm: the missing bit matches the failure — no `r` blocks `cat`, no `x` blocks `./script.sh`; you own the file, so no sudo is needed
- Fix: `chmod` only the missing bit with least privilege (`chmod u+r <file>` or `chmod u+x <script>`), not `777`; `man chmod` for help
- Verify: `ls -l` shows `r--------` (400) for a readable file and `rwxr--r--` (744) for a script, `cat`/`./script.sh` succeeds, verifier `[PASS]`
- Source lab: L07

### Lost or unsure about the current directory on a server (L02)
- Check: `pwd` for the current path, `ls` for visible entries, `ls -a` to include dotfiles, `ls -l` for modes and owners
- Confirm: the prompt shows the short directory name (`~` for home, `home` for `/home`), so a wrong prompt means a wrong location
- Fix: move with relative paths (`cd ..`, `cd dir/`) or absolute paths (`cd /home/user/`), then confirm with `pwd`
- Verify: `pwd` shows the expected path and the prompt matches it, verifier `[PASS]`
- Source lab: L02

### Login orientation: wrong command, permission error, or wrong identity (L01)
- Check: `id`, `pwd`, `hostname`, `uname -a`, `cat /etc/os-release`; use `man <cmd>` or `<cmd> --help` before guessing flags
- Confirm: `command not found` means a typo (for example `df-h` must be `df -h`); `Authorization failed` from `firewall-cmd` as a normal user is polkit denying root-level access, not a broken host
- Fix: correct the command syntax; do not use sudo for read-only orientation and do not change the system
- Verify: the corrected command runs cleanly as `rocky`, `getenforce`/`dnf`/`rpm` respond, verifier `[PASS]`
- Source lab: L01

### Nginx 403 on a new web root (L08)
- Check: `namei -l /var/www/northstar-status/index.html` -> `drwx------ root root northstar-status` blocked nginx.
- Fix: `sudo chown -R nginx:webdevs /var/www/northstar-status && sudo chmod 2750 /var/www/northstar-status && sudo chmod 640 /var/www/northstar-status/index.html`.
- Verify: `ls -ld` shows `drwxr-s--- nginx webdevs`; `sudo ls -l index.html` shows `-rw-r----- nginx webdevs`.
- Source lab: L08

### SELinux web root 403 or custom port bind fail (R16)
- Check: `ls -Zd <dir>` / `sudo semanage fcontext -l -C` -> `var_t` or `user_tmp_t` instead of `httpd_sys_content_t`.
- Fix: `sudo semanage fcontext -a -t httpd_sys_content_t "<dir>(/.*)?" && sudo restorecon -Rv <dir>`; for custom ports add `sudo semanage port -a -t http_port_t -p tcp <port>`. If `semanage` is missing, install `policycoreutils-python-utils`.
- Verify: `ls -Zd` shows `httpd_sys_content_t` and `curl -i http://localhost:8080/` returns `HTTP/1.1 200 OK`.
- Source lab: R16

## Template
### <Symptom / ticket>
- Check:
- Confirm:
- Fix:
- Verify:
- Source lab: G01 / Lxx / Dxx
