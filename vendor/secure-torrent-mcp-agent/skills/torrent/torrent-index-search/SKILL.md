---
name: torrent-index-search
description: Search public torrent indexes through MCP servers when the BitTorrent client has no search plugins. Returns magnets and metadata only. Use for Transmission, Deluge, or qBittorrent with empty plugins.
metadata:
  family: torrent
  version: "1.0"
---

# Index search (no download)

This skill finds magnets. It does not write bytes to disk. After the user picks a row (`torrent-search-choose`), hand the magnet to the client skill.

## Pinned MCP servers

| Server | Repo | Run |
|---|---|---|
| torrent-search-mcp | https://github.com/philogicae/torrent-search-mcp | `uvx torrent-search-mcp --mode stdio` |
| torrent (Jackett + client) | listed on MCP Market as kengbailey/torrent | Jackett Torznab plus a client backend |
| torrentclaw-mcp | https://github.com/torrentclaw/torrentclaw-mcp | `npx torrentclaw-mcp` — title search, not a replacement for official ISOs |

Prefer `torrent-search-mcp` for generic queries. Prefer official project pages (Ubuntu, Debian, Fedora, Arch, Alpine) when the user asked for a distro ISO — fetch the published magnet or `.torrent` from the project's own site instead of a random index.

## Legal gate

Only search for content the user is authorized to fetch (Linux ISOs, public-domain, software the project distributes via torrent). Refuse clearly infringing entertainment queries.

## Env

Servers that scrape public sites usually need no key. Jackett-based servers need `JACKETT_URL` and `JACKETT_API_KEY`. TorrentClaw accepts an optional key for rate limits. Do not put keys in the catalog.

## Tool map

Discover live tools. Typical set:

- `search_torrents` / `search_content` — query, optional source, category, limit
- `get_magnet` / `get_torrent_url` — by result id
- `list_sources`

Call search, then magnet fetch only for the chosen id.

## How to search

1. Keep the query specific (project + version + arch + edition).
2. Request a small limit (10–20). Pass the cleaned list to `torrent-search-choose`.
3. Prefer official / well-seeded rows. Say when a source failed (mirror down) so the user can retry.
4. Do not download the `.torrent` file onto disk unless the client MCP cannot accept a magnet and the user agreed.

## What you return to the client skill

`name`, `size`, `seeders`, `source`, `magnet` or http(s) `.torrent` URL, `infohash` if known.

## Failures

- DNS / block on index hosts — try another source tool or ask the user for a magnet they already have.
- Playwright / crawl4ai missing on torrent-search-mcp — run `uvx --from torrent-search-mcp crawl4ai-setup` via the install orchestrator, do not debug selectors here.
- Empty official-ISO search on public indexes — leave the index and use the project's published torrent page.
