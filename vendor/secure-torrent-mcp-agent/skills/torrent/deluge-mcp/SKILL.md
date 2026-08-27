---
name: deluge-mcp
description: Drive Deluge through native RPC or Web UI MCP. Use when the preferred client is Deluge — add magnet, list torrents, read download path, honor delete safety gates and the Label plugin.
metadata:
  family: torrent
  client: deluge
  version: "1.0"
---

# Deluge MCP

Daemon plus thin clients. No built-in public search. Pair with `torrent-index-search`.

## Pinned MCP servers

| Server | Notes |
|---|---|
| deluge-torrent-mcp (sandymac, Rust) | Native TCP RPC (rencode/zlib, optional TLS). Risky tools off by default. stdio + HTTP/SSE. |
| Generic Web UI wrappers | Talk to `deluge-web` on port 8112 with the Web UI password |

Deluge itself — https://github.com/deluge-torrent/deluge

- Daemon `deluged` (localhost 58846)
- Web UI `deluge-web` at `http://127.0.0.1:8112` (default password `deluge` — change it)
- Thin-client password is in `auth` under the Deluge config dir, not the Web UI password

## Env / connection

Typical names:

- `DELUGE_HOST` — daemon or Web UI host
- `DELUGE_PORT` — `58846` (daemon) or `8112` (Web UI)
- `DELUGE_USER` / `DELUGE_PASSWORD` — daemon auth user
- `DELUGE_WEB_PASSWORD` — Web UI password if the MCP uses JSON over 8112
- `DELUGE_TLS` / pin file — honor when the MCP supports native TLS RPC

Do not expose 58846 or 8112 past localhost without TLS and a non-default password.

## Tool map

Discover live tools. Expect some mix of:

- list / status / info (state, progress, save_path, hash)
- add magnet or .torrent
- pause / resume / queue
- label tools only when the Label plugin is enabled — they appear and disappear
- delete / remove-data — **safety-gated**. Many Deluge MCPs disable these until a config flag is set. Do not try to "force" delete.

Never call a destructive tool that the server marked gated unless the user explicitly asked to remove data and the gate is on.

## Search

Always `torrent-index-search` then add the chosen magnet. Do not scrape the Web UI search box.

## Progress and path

Read `save_path` / `move_completed_path` plus the torrent name. Wait for state `Seeding` or `Paused` after 100%.

## Failures

- Login rejected on 8112 — still the default password, or session cookie expired; re-auth.
- Daemon connection reset — daemon not running, or MCP used Web UI port against native RPC (or the reverse).
- Label tools missing — plugin off; do not treat that as a hard error.
- Add ignored — magnet rejected by a protocol whitelist or disk full.
