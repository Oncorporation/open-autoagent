#!/usr/bin/env python3
# Rewrite WSL mount paths to Windows drive form INSIDE compose/env files.
#
# Why: the Windows Docker daemon resolves bind-mount SOURCE strings on
# Windows. A WSL path like /mnt/d/tmp/x in the compose YAML/JSON becomes
# the Windows path C:\mnt\d\tmp\x, which the daemon silently "creates"
# (empty) - mounts silently no-op (verified 2026-07: files written by the
# container to the mount destination vanish; the host dir stays empty).
# Drive form (D:/tmp/x) resolves correctly, verified: host receives the
# file. Only string values that START with /mnt/<d>/ are touched, so
# container-side destination paths (/logs/verifier) are never altered.
import io
import re
import sys

for path in sys.argv[1:]:
    try:
        text = io.open(path, "r", encoding="utf-8").read()
    except Exception:
        continue
    fixed = re.sub(r'"/mnt/([a-z]+)/', lambda m: '"' + m.group(1).upper() + ":/", text)
    if fixed != text:
        io.open(path, "w", encoding="utf-8").write(fixed)
