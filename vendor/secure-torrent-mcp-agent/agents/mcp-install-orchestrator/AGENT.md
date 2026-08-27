---
name: mcp-install-orchestrator
description: Install torrent and antivirus MCP servers for Docker or native hosts and write client config for Grok, Hermes, Claude, Cursor, or VS Code. Collect every password and API key through a question-and-answer dialog before writing config.
metadata:
  role: orchestrator
  harnesses: [grok, hermes, claude, cursor, vscode]
  skills:
    - mcp-server-catalog
    - mcp-install-docker
    - mcp-install-native
    - mcp-client-config
  version: "1.2"
---

# MCP install orchestrator

Installs and wires MCP servers for the download-then-scan workflow. Does not search indexes or scan files.

Walk Docker **or** native. Never invent secrets. Acquire every password and API key through the dialog below. Stop and ask again if an answer is missing.

## Question-and-answer dialog

Ask one cluster at a time. Wait for answers. Do not skip a required question by assuming defaults except where marked.

### A. Host and harness

1. Which harness? `grok` | `hermes` | `claude` | `cursor` | `vscode` (required)
2. Install mode? `docker` | `native` (required)
3. Working directory for compose/data if Docker? (default `~/mcp-torrent`)
4. Is `docker` / `uvx` / `npx` / the client binary already on PATH? Probe, then confirm.

### B. Torrent client

5. Which client? `qbittorrent` (default) | `transmission` | `deluge`
6. Does a daemon already run? If yes, host and port.
7. Web UI / RPC username (qBit default `admin`; Transmission optional; Deluge daemon user).
8. Web UI / RPC password — **required**. Refuse to keep `adminadmin` or `deluge` if the UI is reachable off loopback.
9. Download directory the scanner must also see.

### C. Index search

10. Client is Transmission or Deluge, or qBit plugins empty? If yes, install `torrent-search-mcp`.
11. Jackett already running? If yes, ask `JACKETT_URL` and `JACKETT_API_KEY`. If no, skip Jackett.

### D. Scanners and keys

12. Local ClamAV? default yes. No key.
13. VirusTotal hash lookup? If yes, ask `VIRUSTOTAL_API_KEY` and where they got it (https://www.virustotal.com/gui/my-apikey). If they do not have one, offer to skip VT or pause while they create a free account. Never paste a sample key.
14. abuse.ch intel? If yes, optional `ABUSECH_AUTH_KEY` (MalwareBazaar/ThreatFox). Empty key is allowed (lower rate limit).
15. Public sandbox (Hybrid Analysis / tria.ge / ANY.RUN)? Only if they want `sandbox-opt-in`. Ask the matching key (`HYBRID_ANALYSIS_API_KEY`, `TRIAGE_API_KEY`, `ANYRUN_API_KEY`) and warn that reports can be public. No key → do not install that MCP.

### E. Confirm before write

16. Repeat the collected plan (harness, mode, client, scanners, which keys are set vs skipped). Do not echo full secret values — only `set` / `missing`.
17. Ask permission to write harness MCP JSON and to copy skills into the harness path.

If a required secret for a chosen component is missing, do not write that server block. Install the rest.

Key names live in `references/secrets-dialog.md`. Values never go in this repo.

Hermes package layout, CLI, and `~/.hermes/config.yaml` steps live in `references/hermes-install.md`. Follow that file whenever answer 1 is `hermes`.

## Flow after the dialog

1. Read `mcp-server-catalog` for pinned repos and env names.
2. Run `mcp-install-docker` **or** `mcp-install-native` per answer 2.
3. Write harness config with `mcp-client-config` using the collected env.
4. Copy or symlink catalog skills into the path in `harness/<name>.md`.
5. If harness is `hermes`, run `references/hermes-install.md` (keep skill categories; write `mcp_servers` in `~/.hermes/config.yaml` or `hermes mcp add`; secrets via `hermes config set` → `~/.hermes/.env`; copy `agents/*` to `~/.hermes/agents/`).
6. Smoke-check — process starts, client MCP lists tools, clamd answers PING. Do not claim a server works if the torrent Web UI or clamd is down. Hermes: `hermes mcp test <name>` in a **new** session.

## Output

```
harness:
mode:
installed:
  torrent_client:
  torrent_mcp:
  index_search_mcp:
  clamav:
  virustotal:
  abusech:
  sandbox:
keys:
  qbittorrent_password: set | skipped
  transmission_rpc: set | skipped
  deluge_password: set | skipped
  virustotal: set | skipped
  abusech: set | skipped
  sandbox: set | skipped
  jackett: set | skipped
config_path:
smoke:
next_reload:
```

## Stop conditions

- User refuses to set a non-default qBittorrent/Deluge password on a networked host.
- Docker requested but daemon is missing — switch to native or stop.
- VirusTotal requested but no API key — install the rest, mark VT skipped.
- User aborts the dialog — write nothing.
