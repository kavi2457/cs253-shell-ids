# Shell-Based Intrusion Detection System

A small IDS pipeline built entirely in Bash + `sed`/`awk`: sanitizes a raw auth log, reports on
targeted ports, builds an hourly attack timeline, and generates `iptables` rules to block
brute-force IPs — while respecting a manually-checked whitelist.

Course project for **CS253** (IIT Kanpur), Assignment 2 (Shell Scripting).

## Scenario

You're the sysadmin for a server that's seeing a spike in unauthorized access attempts. The raw
`auth.log` is messy (inconsistent delimiters, corrupted lines, sensitive usernames) and needs
cleaning before it's useful, then needs turning into: which ports are being targeted, when attacks
peak during the day, and which IPs should actually get firewalled — without blocking trusted ones.

## Pipeline

```
auth.log  →  sanitize.sh  →  clean_log.csv  →  report.sh / timeline.sh / detect.sh
```

1. **`sanitize.sh`** (`sed`) — drops `[CORRUPT-DATA]` lines, anonymizes `user=root` /
   `user=admin` → `user=SYS_ADMIN`, and normalizes `|` delimiters to `,` for a consistent CSV.
2. **`report.sh`** (`awk`) — counts failed-login attempts per targeted port, printed as a table.
3. **`timeline.sh`** (`awk`) — extracts the hour from each failed attempt's timestamp and counts
   attempts per hour (00–23), to show when attacks peak during the day.
4. **`detect.sh`** (`awk` + a manual shell loop) — counts failed attempts per IP, flags any IP
   with **>10** attempts, and for each one **manually loops over the whitelist** (the assignment
   explicitly disallows `grep -f`/`comm`/`diff` for this check) to decide whether to emit an
   `iptables -A INPUT -s <IP> -j DROP` rule.

## Usage

```bash
bash src/sanitize.sh auth.log                                  # -> clean_log.csv
bash src/report.sh clean_log.csv
bash src/timeline.sh clean_log.csv
bash src/detect.sh clean_log.csv whitelist.txt firewall_rules.sh
```

## Demo

The real course-provided `auth.log` isn't included here (not distributing course materials), but
`data/generate_sample_log.py` builds a synthetic stand-in of the same shape (corrupted lines,
root/admin usernames, pipe delimiters, brute-force-shaped IP distribution):

```bash
python3 data/generate_sample_log.py
bash eval/run_pipeline.sh
```

Sample output on the generated data (3000 raw log lines, 29 candidate IPs, 3 whitelisted):

```
Target Port Analysis
--------------------
Port 22   : 761 attempts
Port 443  : 724 attempts
Port 2222 : 751 attempts
Port 8080 : 690 attempts

Hour 00: 120 failed attempts
Hour 01: 110 failed attempts
...

Skipped (whitelisted): 192.168.1.1
Blocked: 192.168.1.10 (83 attempts)
Blocked: 192.168.1.11 (100 attempts)
...
Firewall rules saved to data/firewall_rules.sh
```

`firewall_rules.sh` output format:
```
iptables -A INPUT -s 192.168.1.10 -j DROP # Blocked after 83 failed attempts
```

## Repo layout

```
src/sanitize.sh, detect.sh, report.sh, timeline.sh   # the actual submission
data/generate_sample_log.py                          # generates a synthetic demo log + whitelist
eval/run_pipeline.sh                                  # runs the full 4-stage pipeline end-to-end
```

## Notes

- Windows line-ending (`\r`) handling in the whitelist comparison was a real bug hit during
  development — `sanitize.sh`/`detect.sh` strip `\r` explicitly so whitelist IPs still match
  correctly even if `whitelist.txt` has CRLF line endings.
- `detect.sh` intentionally avoids `grep -f`, `comm`, and `diff` for the whitelist check per the
  assignment's constraints, using a manual `while read` loop instead.
- Posted after the course concluded and grades were released.
