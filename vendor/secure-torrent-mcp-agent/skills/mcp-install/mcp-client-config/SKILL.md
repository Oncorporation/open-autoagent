---
name: mcp-client-config
description: Write MCP server JSON for Claude Desktop or Code, Cursor, Grok, and Hermes, including stdio and HTTP. Use after Docker or native install to wire torrent and scanner servers into the chosen harness.
metadata:
  family: mcp-install
  version: "1.0"
---

# Harness MCP config

Copy snippets from `references/snippets.md`. Replace command paths and env values. Never commit real passwords or `VIRUSTOTAL_API_KEY` into this catalog.

Also copy catalog skills into the harness skill path (see `harness/*.md`). Flatten category folders for Grok, Claude, and Cursor. Keep categories for Hermes.

## Config file locations

| Harness | MCP config | Skills | Agents |
|---|---|---|---|
| Claude Desktop | macOS `~/Library/Application Support/Claude/claude_desktop_config.json`; Windows `%APPDATA%\Claude\claude_desktop_config.json` | `~/.claude/skills/<name>/SKILL.md` | `~/.claude/agents/<name>/AGENT.md` |
| Claude Code | project `.mcp.json` or `claude mcp add` | project `.claude/skills/` | project `.claude/agents/` |
| Cursor | project `.cursor/mcp.json` or `~/.cursor/mcp.json` | `.cursor/skills/<name>/SKILL.md` | point rules at `AGENTS.md` |
| Grok | Grok client MCP settings (stdio command + env) | `/home/workdir/.grok/skills/<name>/SKILL.md` | load `AGENT.md` as project instructions |
| Hermes | Hermes MCP + registry | `~/.hermes/skills/<category>/<name>/SKILL.md` | `~/.hermes/agents/<name>/` |
| VS Code (Copilot) | workspace `.vscode/mcp.json` (top key `servers`) | `.github/skills/<name>/SKILL.md` | `.github/agents/<name>.agent.md` (single file) |

Fix typo when writing Windows Claude path — `%APPDATA%\Claude\claude_desktop_config.json`.

## Shape differences

- Claude Desktop / many stdio clients — top key `mcpServers`, each value `{command, args, env}`.
- Cursor project file — often `mcpServers` the same way; some builds use `mcp.servers`.
- Claude Code CLI — `claude mcp add --transport stdio --env KEY=val name -- command args`.
- HTTP/SSE — `{ "url": "http://127.0.0.1:8000/sse" }` or `serverUrl` depending on client. Loopback plus token.
- Grok — same command/env idea; after editing, reload so `grok-mcp ls` sees the new server.
- Hermes — `mcp_servers` in `~/.hermes/config.yaml` (command/args/env or url). Prefer `hermes mcp add`. Secrets via `hermes config set` → `~/.hermes/.env`. Optional `manifest.json` next to each `AGENT.md`. Full package steps: `agents/mcp-install-orchestrator/references/hermes-install.md`.
- VS Code — workspace `.vscode/mcp.json`, top key `servers` (not `mcpServers`), each stdio entry needs `"type": "stdio"`. Reload from the MCP view after editing.

Merge with existing servers. Do not wipe unrelated entries.

## Skill copy commands

```bash
ROOT=/path/to/secure-torrent-mcp-agent

# Claude / Cursor / Grok / VS Code (flatten)
for s in torrent/qbittorrent-mcp torrent/transmission-mcp torrent/deluge-mcp \
         torrent/torrent-search-choose torrent/torrent-index-search \
         malware/scan-orchestrate malware/clamav-local malware/virustotal-lookup \
         malware/malware-sandbox malware/abusech-intel \
         mcp-install/mcp-server-catalog mcp-install/mcp-install-docker \
         mcp-install/mcp-install-native mcp-install/mcp-client-config; do
  name=$(basename "$s")
  # dest is harness-specific; example Grok
  cp -R "$ROOT/skills/$s" "/home/workdir/.grok/skills/$name"
  # VS Code workspace: cp -R "$ROOT/skills/$s" ".github/skills/$name"
done

# Hermes (keep category)
cp -R "$ROOT/skills/torrent" ~/.hermes/skills/
cp -R "$ROOT/skills/malware" ~/.hermes/skills/
cp -R "$ROOT/skills/mcp-install" ~/.hermes/skills/
mkdir -p ~/.hermes/agents
cp -R "$ROOT/agents/." ~/.hermes/agents/
```

Hermes smoke uses `hermes mcp list` / `hermes mcp test <name>` after a new session. Do not flatten categories.

Copy `agents/*` next to the harness agent dir. Subagents do not inherit skills — each `AGENT.md` already lists `skills:`.

## Smoke after reload

In the harness session:

1. List tools. Expect torrent add/list and optionally VT/ClamAV.
2. Call the client version/session tool.
3. If tools are missing, the config was not loaded — check JSON commas, command PATH, and that stdio processes stay up (run the command in a terminal).

## Secrets

Collect values with the install orchestrator dialog (`agents/mcp-install-orchestrator/references/secrets-dialog.md`). Passwords live in the harness config env block or in a root-only `.env` the command reads. Rotate any example `adminadmin` before opening the Web UI off loopback. Never write filled keys into this catalog.
