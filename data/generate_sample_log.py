#!/usr/bin/env python3
"""
Generates a synthetic raw auth.log + whitelist.txt to demo the IDS pipeline,
since the real course-provided dataset isn't included here (see README).
Includes some [CORRUPT-DATA] lines and root/admin usernames so sanitize.sh
has something real to do.

Usage:
    python3 data/generate_sample_log.py
"""
import random

random.seed(0)

IPS = [f"192.168.1.{i}" for i in range(1, 30)]
PORTS = [22, 2222, 8080, 443]
USERS = ["root", "admin", "deploy", "test"]

lines = []
for _ in range(3000):
    ts = f"2026-02-18 {random.randint(0,23):02d}:{random.randint(0,59):02d}:{random.randint(0,59):02d}"
    ip = random.choice(IPS)
    port = random.choice(PORTS)
    user = random.choice(USERS)
    if random.random() < 0.02:
        lines.append(f"{ts}|[CORRUPT-DATA]|garbage")
        continue
    lines.append(f"{ts}|Failed password for user={user}|ip={ip}|port={port}")

with open("data/auth.log", "w") as f:
    f.write("\n".join(lines))
print(f"wrote data/auth.log ({len(lines)} lines)")

# Whitelist a handful of IPs that appear frequently, so detect.sh has
# something real to skip.
with open("data/whitelist.txt", "w") as f:
    f.write("192.168.1.1\n192.168.1.2\n192.168.1.3\n")
print("wrote data/whitelist.txt")
