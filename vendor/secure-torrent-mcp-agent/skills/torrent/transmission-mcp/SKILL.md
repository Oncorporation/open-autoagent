---
name: transmission-mcp
description: Drive Transmission through its JSON-RPC MCP servers. Use when the preferred client is Transmission or qBittorrent is not connected — add magnet or URL, list, start, stop, free-space, and read downloadDir.
metadata:
  family: torrent
  client: transmission
  version: "1.0"
---

# Transmission MCP

Lightweight daemon. No built-in search and no RSS. Pair with `torrent-index-search` plus `torrent-search-choose`.

## Pinned MCP servers

| Server | Repo | Run |
|---|---|---|
| philogicae/transmission-mcp | https://github.com/philogicae/transmission-mcp | `uvx transmission-mcp` or `pip install transmission-mcp` |
| cronus42/transmission-mcp | https://github.com/cronus42/transmission-mcp | local setup script, stdio |
| montyanderson/transmission-mcp | https://github.com/montyanderson/transmission-mcp | Node `dist/index.js` |

Transmission itself — https://github.com/transmission/transmission — RPC default `http://127.0.0.1:9091/transmission/rpc`.

## Env

- `TRANSMISSION_URL` — `http://127.0.0.1:9091` (some servers want the `/transmission/rpc` suffix)
- `TRANSMISSION_HOST` + `TRANSMISSION_PORT` — split form used by some servers (`9091`)
- `TRANSMISSION_USER` / `TRANSMISSION_USERNAME`
- `TRANSMISSION_PASS` / `TRANSMISSION_PASSWORD`
- Optional `TRANSMISSION_DOWNLOAD_DIR` when the MCP also wraps the daemon container

RPC must be enabled. Do not disable the RPC whitelist on a public interface.

## Tool map

Discover live names, then:

- `add_torrent` / `transmission_add_torrent` — magnet, URL, or base64 `.torrent`. Pass `download_dir` when the user named a destination.
- `list_torrents` / `transmission_list_torrents` / `get_recently_active`
- `get_torrent` / `get_torrent_details` / `get_torrent_info` — `downloadDir`, `percentDone`, `files`, `hashString`, `id`
- `start_torrent` / `stop_torrent` / `verify_torrent` / `reannounce_torrent`
- `remove_torrent` — never set delete-local-data unless the user asked
- `free_space` — check before add when the torrent size is known
- `get_session` / `get_session_stats`

Transmission identifies torrents by numeric `id` and by `hashString`. Prefer hash when talking back to the orchestrator.

## Search

There is no plugin search. Always use `torrent-index-search`, then add the chosen magnet.

`search_torrents` on some Transmission MCPs filters the *local queue* by name, not the public web. Do not treat those hits as index results.

## Progress and path

`percentDone == 1` and status `seeding` / `finished`. File paths are `downloadDir` + file name from `files[]`.

Call `free_space` on `downloadDir` before adding large ISOs.

## Failures

- 409 Conflict — missing or stale `X-Transmission-Session-Id`; the MCP should retry. If it does not, restart the MCP process.
- Connection refused on 9091 — daemon down or RPC bind address is not reachable from the MCP container (use host gateway IP, not `localhost`, when MCP runs in Docker and Transmission does not).
- Auth failed — `rpc-authentication-required` set but env empty.
