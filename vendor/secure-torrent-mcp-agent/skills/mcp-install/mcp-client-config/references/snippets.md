# MCP JSON snippets

Replace paths and secrets. Keys shown are names only.

## Claude Desktop / Claude Code / generic stdio

File: `claude_desktop_config.json` or project `.mcp.json`

```json
{
  "mcpServers": {
    "qbittorrent": {
      "command": "qbittorrent-mcp-rs",
      "args": [
        "--qbittorrent-host", "127.0.0.1",
        "--qbittorrent-port", "8080",
        "--qbittorrent-username", "admin",
        "--qbittorrent-password", "CHANGE_ME"
      ]
    },
    "transmission": {
      "command": "uvx",
      "args": ["transmission-mcp"],
      "env": {
        "TRANSMISSION_URL": "http://127.0.0.1:9091",
        "TRANSMISSION_USER": "CHANGE_ME",
        "TRANSMISSION_PASS": "CHANGE_ME"
      }
    },
    "torrent-search": {
      "command": "uvx",
      "args": ["torrent-search-mcp", "--mode", "stdio"]
    },
    "virustotal": {
      "command": "npx",
      "args": ["-y", "@burtthecoder/mcp-virustotal"],
      "env": {
        "VIRUSTOTAL_API_KEY": "CHANGE_ME"
      }
    }
  }
}
```

nqbtc variant:

```json
{
  "mcpServers": {
    "nqbtc": {
      "command": "npx",
      "args": [
        "nqbtc",
        "mcp",
        "--base-url=http://127.0.0.1:8080/api/v2",
        "--username=admin",
        "--password=CHANGE_ME"
      ]
    }
  }
}
```

## Cursor

Project `.cursor/mcp.json` (same `mcpServers` block as above in current Cursor builds).

If the workspace uses the older shape:

```json
{
  "mcp": {
    "servers": {
      "qbittorrent": {
        "command": "qbittorrent-mcp-rs",
        "args": [
          "--qbittorrent-host", "127.0.0.1",
          "--qbittorrent-port", "8080",
          "--qbittorrent-username", "admin",
          "--qbittorrent-password", "CHANGE_ME"
        ]
      }
    }
  }
}
```

## VS Code (Copilot)

Workspace `.vscode/mcp.json` — top key `servers` (not `mcpServers`), stdio entries need `"type": "stdio"`:

```json
{
  "servers": {
    "qbittorrent": {
      "type": "stdio",
      "command": "qbittorrent-mcp-rs",
      "args": [
        "--qbittorrent-host", "127.0.0.1",
        "--qbittorrent-port", "8080",
        "--qbittorrent-username", "admin",
        "--qbittorrent-password", "CHANGE_ME"
      ]
    },
    "transmission": {
      "type": "stdio",
      "command": "uvx",
      "args": ["transmission-mcp"],
      "env": {
        "TRANSMISSION_URL": "http://127.0.0.1:9091",
        "TRANSMISSION_USER": "CHANGE_ME",
        "TRANSMISSION_PASS": "CHANGE_ME"
      }
    },
    "torrent-search": {
      "type": "stdio",
      "command": "uvx",
      "args": ["torrent-search-mcp", "--mode", "stdio"]
    },
    "virustotal": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@burtthecoder/mcp-virustotal"],
      "env": {
        "VIRUSTOTAL_API_KEY": "CHANGE_ME"
      }
    }
  }
}
```

Reload from the MCP view (or reload the window) after editing. Confirm tools appear in the MCP panel before running download-orchestrator.

## Grok

Register the same command + args + env in Grok MCP settings. After reload:

```bash
grok-mcp check
grok-mcp ls --query torrent
grok-mcp ls --query virus
```

Use exact tool names from `ls`. Skills belong in `/home/workdir/.grok/skills/<kebab-name>/` with `name` matching the folder.

## Hermes

Config file: `~/.hermes/config.yaml` key `mcp_servers`. Secrets: `~/.hermes/.env` (`hermes config set KEY value`). Package install: `agents/mcp-install-orchestrator/references/hermes-install.md`.

CLI:

```bash
hermes mcp add qbittorrent --command qbittorrent-mcp-rs --args \
  --qbittorrent-host 127.0.0.1 --qbittorrent-port 8080 \
  --qbittorrent-username admin --qbittorrent-password CHANGE_ME
hermes mcp add transmission --command uvx --args transmission-mcp
hermes mcp add torrent-search --command uvx --args torrent-search-mcp --mode stdio
hermes mcp add virustotal --command npx --args -y @burtthecoder/mcp-virustotal
hermes config set VIRUSTOTAL_API_KEY CHANGE_ME
hermes mcp list
hermes mcp test qbittorrent
```

YAML (merge; `${VAR}` reads `.env`):

```yaml
mcp_servers:
  qbittorrent:
    command: qbittorrent-mcp-rs
    args:
      - --qbittorrent-host
      - 127.0.0.1
      - --qbittorrent-port
      - "8080"
      - --qbittorrent-username
      - admin
      - --qbittorrent-password
      - ${QBITTORRENT_PASSWORD}
  virustotal:
    command: npx
    args: ["-y", "@burtthecoder/mcp-virustotal"]
    env:
      VIRUSTOTAL_API_KEY: "${VIRUSTOTAL_API_KEY}"
```

Copy skills with categories (do not flatten):

```
~/.hermes/skills/torrent/qbittorrent-mcp/SKILL.md
~/.hermes/skills/malware/clamav-local/SKILL.md
~/.hermes/skills/mcp-install/mcp-client-config/SKILL.md
```

Agents + `manifest.json`:

```
~/.hermes/agents/download-orchestrator/AGENT.md
~/.hermes/agents/mcp-install-orchestrator/AGENT.md
```

New session or `/reset` after skill copy. Do not put secrets in the manifest.

## HTTP / SSE (only if the MCP was started in HTTP mode)

```json
{
  "mcpServers": {
    "transmission-http": {
      "url": "http://127.0.0.1:8000/mcp"
    }
  }
}
```

Some clients want `serverUrl` instead of `url`. Bind loopback. Add a bearer token env if the server supports it (`QBITTORRENT_HTTP_AUTH_TOKEN`).
