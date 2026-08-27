# Secrets dialog — names only

Ask. Do not store values in this catalog.

| Component | Prompt | Env name | Required if chosen |
|---|---|---|---|
| qBittorrent Web UI | Web UI username | `QBITTORRENT_USERNAME` / `QBT_USER` | yes |
| qBittorrent Web UI | Web UI password | `QBITTORRENT_PASSWORD` / `QBT_PASS` | yes |
| Transmission RPC | RPC username | `TRANSMISSION_USER` | if daemon auth on |
| Transmission RPC | RPC password | `TRANSMISSION_PASS` | if daemon auth on |
| Deluge Web UI | Web UI password | `DELUGE_WEB_PASSWORD` | if using 8112 |
| Deluge daemon | daemon user + password | `DELUGE_USER` `DELUGE_PASSWORD` | if using 58846 |
| Jackett | base URL | `JACKETT_URL` | if Jackett search |
| Jackett | API key | `JACKETT_API_KEY` | if Jackett search |
| VirusTotal | API key from VT account | `VIRUSTOTAL_API_KEY` | if VT MCP installed |
| abuse.ch | auth key | `ABUSECH_AUTH_KEY` | optional |
| Hybrid Analysis | API key | `HYBRID_ANALYSIS_API_KEY` | if that sandbox |
| tria.ge | API key | `TRIAGE_API_KEY` | if that sandbox |
| ANY.RUN | API key | `ANYRUN_API_KEY` | if that sandbox |
| HTTP MCP token | bearer for SSE/HTTP MCP | `QBITTORRENT_HTTP_AUTH_TOKEN` | if HTTP transport |

Where to get keys (tell the user, do not fetch for them):

- VirusTotal — https://www.virustotal.com/gui/my-apikey
- MalwareBazaar / ThreatFox / URLhaus — https://bazaar.abuse.ch/api/ and https://auth.abuse.ch
- Hybrid Analysis — vendor account API
- tria.ge — vendor account API
- ANY.RUN — vendor account API
- Jackett — Jackett UI → API key

Write values only into the harness MCP env block or a root-only `.env` outside this repo.
