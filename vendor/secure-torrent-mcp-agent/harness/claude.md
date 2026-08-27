# Claude Code / Claude Desktop

Project:

```
.claude/agents/<agent-name>/AGENT.md
.claude/skills/<skill-name>/SKILL.md
```

Personal: `~/.claude/skills/` and `~/.claude/agents/`.

Subagents do not inherit skills. On each AGENT.md, list `skills:` in frontmatter (already drafted). Flatten category folders so Claude sees `.claude/skills/qbittorrent-mcp/`, not nested `torrent/`.

MCP: Claude Desktop `claude_desktop_config.json` `mcpServers` block. Claude Code `claude mcp add` or project `.mcp.json`. Use `mcp-client-config` and `references/snippets.md`.

Desktop config paths:

- macOS `~/Library/Application Support/Claude/claude_desktop_config.json`
- Windows `%APPDATA%\Claude\claude_desktop_config.json`
