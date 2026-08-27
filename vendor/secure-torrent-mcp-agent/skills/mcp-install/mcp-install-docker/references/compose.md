# Starter compose

Adapt. Do not commit filled passwords.

```yaml
name: mcp-torrent

services:
  qbittorrent:
    image: lscr.io/linuxserver/qbittorrent:latest
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=UTC
      - WEBUI_PORT=8080
    volumes:
      - ./data/qbit/config:/config
      - ./data/downloads:/downloads
    ports:
      - "127.0.0.1:8080:8080"
      - "6881:6881"
      - "6881:6881/udp"
    restart: unless-stopped

  # Alternative client — comment qbit out if you use this
  # transmission:
  #   image: lscr.io/linuxserver/transmission:latest
  #   environment:
  #     - PUID=1000
  #     - PGID=1000
  #     - TZ=UTC
  #     - USER=${TRANSMISSION_USER}
  #     - PASS=${TRANSMISSION_PASS}
  #   volumes:
  #     - ./data/transmission/config:/config
  #     - ./data/downloads:/downloads
  #   ports:
  #     - "127.0.0.1:9091:9091"
  #     - "51413:51413"
  #     - "51413:51413/udp"
  #   restart: unless-stopped

  clamav:
    image: clamav/clamav:latest
    volumes:
      - ./data/clamav:/var/lib/clamav
      - ./data/downloads:/downloads:ro
    ports:
      - "127.0.0.1:3310:3310"
    restart: unless-stopped
```

`.env` example (names only):

```
QBITTORRENT_USERNAME=admin
QBITTORRENT_PASSWORD=change-me
TRANSMISSION_USER=
TRANSMISSION_PASS=
VIRUSTOTAL_API_KEY=
```

Host-side MCP processes stay outside Compose. Example after compose is up:

```bash
# qBit MCP (pick one)
brew install nicholaswilde/tap/qbittorrent-mcp-rs
# or: npx nqbtc mcp --base-url=http://127.0.0.1:8080/api/v2

# Transmission MCP
uvx transmission-mcp

# Index search (Transmission / Deluge)
uvx torrent-search-mcp --mode stdio

# VirusTotal
npx -y @burtthecoder/mcp-virustotal
```
