---
name: qbittorrent-mcp
description: Drive qBittorrent through a Web UI MCP server. Use when searching via qBit plugins, adding a magnet or URL, listing torrents, reading save_path, or polling download progress on a qBittorrent instance.
metadata:
  family: torrent
  client: qbittorrent
  version: "1.0"
---

# qBittorrent MCP

Preferred torrent client for this catalog. Ad-free GPL Web UI plus search plugins.

This skill does not start qBittorrent. If tools are missing, send the user to `mcp-install-orchestrator`.

## Pinned MCP servers

Use one. Prefer the first that is already connected.

| Server | Repo | Run |
|---|---|---|
| qbittorrent-mcp-rs | https://github.com/nicholaswilde/qbittorrent-mcp-rs | brew / cargo binary, stdio or HTTP |
| nqbtc | https://github.com/yjl9903/nqbtc | `npx nqbtc mcp` |
| qbit-mcp | https://github.com/jabberjabberjabber/qbit-mcp | `uv` + FastMCP |
| qbittorrent-mcp (FastMCP) | https://github.com/pickpppcc/qbittorrent-mcp | Python stdio |
| qbittorrent-agent | https://github.com/Knuckles-Team/qbittorrent-agent | `uvx --from qbittorrent-agent qbittorrent-mcp` |

qBittorrent itself — https://github.com/qbittorrent/qBittorrent — Web UI default `http://127.0.0.1:8080`.

## Env / flags

Common names (map whichever the connected server uses):

- `QBITTORRENT_HOST` / `QBT_URL` / `--qbittorrent-host` — host or base URL
- `QBITTORRENT_PORT` — `8080` if the host has no scheme
- `QBITTORRENT_USERNAME` / `QBT_USER` — default `admin`
- `QBITTORRENT_PASSWORD` / `QBT_PASS` — required; never ship `adminadmin` on a reachable interface
- `QBITTORRENT_WEBUI_BASE_URL` — nqbtc wants `http://host:8080/api/v2`

CSRF and Host header validation in qBit Web UI must allow the MCP host. Bypass local-auth only on loopback.

## Tool map

Names vary. Discover the live tools first, then match intent:

- Search — `search_torrents`, list/install/update search plugins
- Add — `add_torrent` (magnet, http(s) URL, or local .torrent)
- List — `list_torrents` / `qbt_list_torrents` with filter, category, sort
- Inspect — `inspect_torrent`, `get_torrent_files` — read `save_path`, `content_path`, `progress`, `state`, `hash`
- Control — pause / resume / delete / recheck
- Wait — `wait_for_torrent_status` when present; else poll list/inspect every few seconds

Do not call delete with `delete files = true` unless the user said to remove data.

## Search

1. List plugins. If none are enabled, either install the official plugin pack the user approves or fall back to `torrent-index-search`.
2. Run search. Cap displayed hits with `torrent-search-choose`.
3. After a pick, add by magnet or URL. Set category and save path when the tool accepts them.

## Progress and path

Poll until `progress` is 1 (or 100) and `state` is `uploading` / `stalledUP` / `pausedUP`, or until error / missing files / 0 peers for a long stall.

Return `hash`, `name`, `save_path`, and each completed file path. qBit stores files under `save_path` + torrent name unless "keep top-level folder" is off.

## Failures

- 403 / Forbidden — Web UI CSRF, subnet whitelist, or bad password.
- Empty search — plugins missing or blocked; use `torrent-index-search`.
- Add succeeds but path empty — torrent still checking; keep polling, do not hand an incomplete path to the scanner.
- Multiple instances — pass the instance name the user named (`QBITTORRENT_INSTANCES__N__NAME`).
