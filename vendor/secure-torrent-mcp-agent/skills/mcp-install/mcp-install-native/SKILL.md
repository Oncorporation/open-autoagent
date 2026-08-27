---
name: mcp-install-native
description: Install torrent clients, ClamAV, and MCP servers with system packages plus uv, npx, pip, or Homebrew. Use when the user chose native mode for mcp-install-orchestrator.
metadata:
  family: mcp-install
  mode: native
  version: "1.0"
---

# Native install

No Compose. Use OS packages for long-running daemons and `uvx` / `npx` / brew for MCP stdio processes the harness will spawn.

## 1. Daemons

### Linux (Debian/Ubuntu)

```bash
sudo apt-get update
# pick one client
sudo apt-get install -y qbittorrent-nox
# or: sudo apt-get install -y transmission-daemon
# or: sudo apt-get install -y deluged deluge-web
sudo apt-get install -y clamav clamav-daemon
sudo systemctl enable --now clamav-freshclam clamav-daemon
```

qBittorrent-nox has no systemd unit on every distro. Run it as the user that owns the download dir:

```bash
qbittorrent-nox --webui-port=8080
```

Set the Web UI password on first browse. Bind Web UI to localhost in the client settings.

### macOS

```bash
brew install qbittorrent-nox   # or transmission, deluge
brew install clamav
# edit /opt/homebrew/etc/clamav/freshclam.conf and clamd.conf from the .sample files
freshclam
brew services start clamav
```

### Windows

Install qBittorrent from https://www.qbittorrent.org (enable Web UI, port 8080, localhost).
ClamAV official Windows build or skip local AV and use hash-cloud only.
MCP servers need a current Node 22+ and/or `uv`.

## 2. MCP CLIs

Need `uv` (https://astral.sh/uv) and Node 22+.

```bash
# qBit — pick one
brew tap nicholaswilde/tap && brew install qbittorrent-mcp-rs
# or: npm i -g nqbtc
# or: uvx --from qbittorrent-agent qbittorrent-mcp

# Transmission
uvx transmission-mcp

# Index search
uvx --from torrent-search-mcp crawl4ai-setup   # first time only
uvx torrent-search-mcp --mode stdio

# VirusTotal
npx -y @burtthecoder/mcp-virustotal
```

Do not wrap these in systemd unless the harness uses HTTP/SSE. stdio servers are child processes of Claude/Cursor/Grok/Hermes.

## 3. PATH and users

- The harness must see the binary (`which qbittorrent-mcp-rs`, `which uvx`, `which npx`).
- clamd must read the download directory. Add the user to the `clamav` group or set `User` in clamd.conf to the downloader.
- On Linux, `clamdscan --fdpass` avoids extra permission copies.

## 4. Smoke

```bash
# client
curl -sf -o /dev/null http://127.0.0.1:8080 || curl -sf -o /dev/null http://127.0.0.1:9091
# clamd
clamdscan --ping || clamdscan -V
# MCP binary present
command -v qbittorrent-mcp-rs || command -v uvx
```

Then `mcp-client-config`.

## Failures

- `freshclam` mirror errors — wait and retry; do not scan with empty CVD.
- qBittorrent "banned client" / CSRF — disable CSRF only for loopback or add the MCP Origin.
- `uvx` first run needs network to fetch wheels. Offline hosts must vendor the wheels first.
- Homebrew ClamAV does not run until the `.sample` configs are copied. That is the usual macOS failure.
