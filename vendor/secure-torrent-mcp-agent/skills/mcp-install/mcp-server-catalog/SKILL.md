---
name: mcp-server-catalog
description: Pinned OSS MCP servers for torrent clients and malware scanning, with repo URLs, licenses, env vars, and Docker vs native notes. Use first when installing or wiring download-then-scan.
metadata:
  family: mcp-install
  version: "1.0"
---

# Server catalog

Minimum working set — one torrent client MCP + ClamAV and/or VirusTotal.

Add `torrent-search-mcp` when the client is Transmission or Deluge, or when qBittorrent search plugins are empty.

Read `references/servers.md` for the full pin table. Summary below.

## Torrent clients (pick one)

| Client | Why pick it | MCP pin | Client ports |
|---|---|---|---|
| qBittorrent | Default. Search plugins, categories, Web UI | nicholaswilde/qbittorrent-mcp-rs (or nqbtc / qbit-mcp) | 8080 Web UI |
| Transmission | Small daemon, no search | philogicae/transmission-mcp | 9091 RPC |
| Deluge | Thin client / label plugin | deluge-torrent-mcp or Web UI wrapper | 58846 daemon, 8112 Web UI |

All three clients are ad-free open source. Do not install µTorrent or ad-supported forks for this workflow.

## Index search (optional)

- philogicae/torrent-search-mcp — `uvx torrent-search-mcp --mode stdio`
- Jackett-backed torrent MCP if the user already runs Jackett

## Scanners

| Engine | Pin | Key | Leaves host? |
|---|---|---|---|
| ClamAV | a2amarket/mcp-clamav or clamd + clamdscan | no | no |
| VirusTotal | BurtTheCoder/mcp-virustotal (`npx -y @burtthecoder/mcp-virustotal`) | `VIRUSTOTAL_API_KEY` | hash only unless upload opted in |
| abuse.ch | community MCP wrapping MB/ThreatFox/URLhaus | optional | lookup only |
| Sandbox | Hybrid Analysis / tria.ge / ANY.RUN MCP | vendor key | yes |

## Env checklist (names only)

- qBit — `QBITTORRENT_HOST`, `QBITTORRENT_PORT`, `QBITTORRENT_USERNAME`, `QBITTORRENT_PASSWORD`
- Transmission — `TRANSMISSION_URL`, `TRANSMISSION_USER`, `TRANSMISSION_PASS`
- Deluge — `DELUGE_HOST`, `DELUGE_PORT`, `DELUGE_PASSWORD`
- ClamAV — `CLAMD_HOST`, `CLAMD_PORT` or `CLAMD_SOCKET`
- VT — `VIRUSTOTAL_API_KEY`

Never write filled secrets into this catalog.

## Compatibility notes

- MCP in Docker cannot use `localhost` to reach a client on the host — use `host.docker.internal` (Desktop) or the host gateway IP.
- stdio MCP processes must stay in the foreground. Compose services that daemonize will look "installed" and still fail the client handshake.
- HTTP/SSE MCP needs a loopback bind plus a token. Do not publish `:3000` / `:8000` on `0.0.0.0` without auth.
