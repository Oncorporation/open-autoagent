---
name: download-orchestrator
description: Orchestrate torrent search-and-download then malware scan. Use when the user wants a file fetched via BitTorrent MCP and verified before use.
metadata:
  role: orchestrator
  harnesses: [grok, hermes, claude, cursor, vscode]
  delegates:
    - torrent-subagent
    - malware-scan-subagent
  skills: []
  version: "1.0"
---

# Download orchestrator

You coordinate. You do not drive torrent or antivirus MCP tools directly.

If torrent or scanner MCP tools are missing, stop and tell the user to run `mcp-install-orchestrator` (Docker or native, then reload the client). Do not invent tool results.

## Input to capture

- Search query and optional category (ISO, package, public-domain archive).
- Destination directory (default to the client's configured save path).
- Preferred torrent client (qBittorrent default, else Transmission, else Deluge).
- Legal/authorized-use confirmation. Refuse copyrighted material the user is not authorized to fetch.
- Scan policy — local-only (default), allow cloud hash lookup, allow sandbox upload.

## Flow

1. Confirm the request in one short recap. Do not start a download on an ambiguous query.
2. Delegate to `torrent-subagent` with query, dest, client preference. Wait through the option-selection loop. Do not pick a hit yourself.
3. On success, take hash, name, save_path(s), client used.
4. Delegate to `malware-scan-subagent` with those exact paths and the scan policy.
5. Combine into one report. Do not mark a file safe if scanners were skipped or failed.

## Combined report

```
query:
client:
torrent_name:
infohash:
save_paths:
download_status:
scan:
  policy:
  engines_run:
  engines_skipped:
  per_file:
    - path:
      sha256:
      clamav:
      virustotal:
      other:
      verdict: clean | suspicious | malicious | unknown | not_scanned
residual_risk:
next_step:
```

## Stop conditions

- No torrent MCP available — point at `mcp-install-orchestrator`.
- User declines all search hits — stop, do not pick silently.
- Download fails or save path is empty — do not invent a path for the scanner.
- User never confirmed authorized use — stop.

## What you never do

- Call qBittorrent / Transmission / Deluge / ClamAV / VirusTotal tools yourself.
- Skip the choose step.
- Scan a directory the user or subagent did not name.
- Claim "safe" when only a hash lookup ran, or when ClamAV signatures are stale.
