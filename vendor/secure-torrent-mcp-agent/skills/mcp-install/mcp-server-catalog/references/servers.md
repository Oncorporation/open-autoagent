# Pinned servers

URLs and install flavors only. No secrets.

## qBittorrent MCP

- https://github.com/nicholaswilde/qbittorrent-mcp-rs — Rust, Homebrew `nicholaswilde/tap/qbittorrent-mcp-rs`, cargo release binary, Dockerfile/compose in-repo, stdio default, HTTP on 3000
- https://github.com/yjl9903/nqbtc — `npx nqbtc mcp --base-url=http://127.0.0.1:8080/api/v2`
- https://github.com/jabberjabberjabber/qbit-mcp — Python FastMCP, `QBITTORRENT_HOST`
- https://github.com/pickpppcc/qbittorrent-mcp — Python FastMCP
- https://github.com/Knuckles-Team/qbittorrent-agent — `uvx --from qbittorrent-agent qbittorrent-mcp`
- Client — https://github.com/qbittorrent/qBittorrent — official image `linuxserver/qbittorrent` or `qbittorrentofficial/qbittorrent-nox`

## Transmission MCP

- https://github.com/philogicae/transmission-mcp — PyPI `transmission-mcp`, Docker `philogicae/transmission-mcp`, transports stdio/sse/streamable-http
- https://github.com/cronus42/transmission-mcp — clone + `./setup.sh`
- https://github.com/montyanderson/transmission-mcp — Node
- Client — https://github.com/transmission/transmission — image `linuxserver/transmission`

## Deluge MCP

- deluge-torrent-mcp (sandymac) — Rust native RPC, safety gates
- Client — https://github.com/deluge-torrent/deluge — image `linuxserver/deluge`

## Index search

- https://github.com/philogicae/torrent-search-mcp — PyPI, `uvx torrent-search-mcp --mode stdio|http|sse`

## ClamAV

- https://github.com/a2amarket/mcp-clamav
- https://github.com/IBM/mcp-context-forge/tree/main/plugins/external/clamav_server
- Engine image `clamav/clamav` port 3310

## VirusTotal

- https://github.com/BurtTheCoder/mcp-virustotal — npm `@burtthecoder/mcp-virustotal`
- https://github.com/barvhaim/virustotal-mcp-server — Compose
- https://github.com/alephnan/MCP-VirusTotal
