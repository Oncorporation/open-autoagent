---
name: mcp-install-docker
description: Install torrent clients, ClamAV, and MCP servers with Docker Compose. Use when the user chose Docker mode for mcp-install-orchestrator.
metadata:
  family: mcp-install
  mode: docker
  version: "1.0"
---

# Docker / Compose install

Do not publish Web UIs or RPC ports on the public internet. Bind `127.0.0.1` or a private overlay only.

Copy the starter file in `references/compose.md` into a working directory the user owns (not this catalog). Fill env via a sibling `.env` that stays out of git.

## Layout

```
~/mcp-torrent/                 # user-chosen dir
├── compose.yaml
├── .env                       # secrets, never committed
└── data/
    ├── qbit/config
    ├── qbit/downloads
    └── clamav
```

Default network name `mcp_torrent`. Download volume must be mounted on **both** the torrent client and clamd so path scans work.

## What to run

Always:

- One client — `linuxserver/qbittorrent` (default) or `linuxserver/transmission` or `linuxserver/deluge`
- `clamav/clamav` with `/data/downloads` mounted read-only at the same in-container path the client uses

MCP servers:

- Prefer **stdio MCP on the host** (`uvx`, `npx`, brew binary) even when the *client* is in Docker. The harness launches stdio itself.
- Use a containerized MCP only when the server ships a maintained image (philogicae/transmission-mcp, barvhaim VT compose). Then give it `network_mode: host` or `extra_hosts` so `TRANSMISSION_URL` / `QBITTORRENT_HOST` is reachable.

## Host vs container addressing

| MCP runs | Client runs | Host value to use |
|---|---|---|
| host stdio | host binary | `127.0.0.1` |
| host stdio | Docker published to 127.0.0.1 | `127.0.0.1` + published port |
| Docker MCP | Docker client same compose network | service name (`qbittorrent`) |
| Docker MCP | client on host | `host.docker.internal` or host gateway |

Never set `QBITTORRENT_HOST=localhost` inside a MCP container unless network_mode is host.

## Ports (loopback)

- qBittorrent Web UI `127.0.0.1:8080:8080`
- Transmission RPC `127.0.0.1:9091:9091`
- Deluge Web UI `127.0.0.1:8112:8112`
- clamd `127.0.0.1:3310:3310`
- Optional HTTP MCP `127.0.0.1:8000:8000`

Peer ports (6881/tcp+udp, 51413) may bind all interfaces so swarms work. That is not the Web UI.

## Freshclam

First `clamav/clamav` start downloads signatures and can take several minutes. Do not smoke-test scans until `clamdscan --ping` or logs show `clamd started`.

## Smoke

```bash
docker compose ps
curl -sf -o /dev/null http://127.0.0.1:8080   # qBit
curl -sf -o /dev/null http://127.0.0.1:9091   # Transmission
docker compose exec clamav clamdscan --ping || true
```

Then hand off to `mcp-client-config` to register the **host** stdio commands.

## Stop / don't

- Do not `ports: "8080:8080"` on `0.0.0.0` for a default-password Web UI.
- Do not skip a download volume mount and then expect ClamAV to see files.
- Do not claim install success if compose is up but the Web UI still returns connection refused.
