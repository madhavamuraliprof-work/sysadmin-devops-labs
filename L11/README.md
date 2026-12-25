# L11 — Log Search & Error Triage

**Ticket:** Northstar Logistics `#1104` (Checkout API intermittent failures)  
**Host:** Rocky Linux 9.9 (`192.168.116.133`)  
**RCA:** None (clean run)

## What Happened
Needed to pull all `ERROR` and `CRITICAL` entries from `app.log` with exact line numbers and count failures by severity without missing mixed-case logs.

## Commands Used
- `grep -iEn "error|critical" app.log` — Found 5 failing lines (lines 4, 5, 8, 9, 11) across `ERROR`, `error`, and `CRITICAL`.
- `grep -iEc "error|critical" app.log` — Confirmed total failure count (`5`).
- `awk '{print $3}' errors-summary.txt | sort | uniq -c` — Grouped severity counts (`3 ERROR`, `1 error`, `1 CRITICAL`).

## Quick Takeaway
Always pass `-i` to `grep` when searching logs (`ERROR` vs `error`), pipe to `| tail -n 20` on large files so SSH doesn't flood, and run `sort` before `uniq -c`.
