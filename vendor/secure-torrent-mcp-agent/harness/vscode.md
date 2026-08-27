# VS Code (Copilot)

Skills: workspace `.github/skills/<skill-name>/SKILL.md` (`.agents/skills/` and `.claude/skills/` also work). User-level: `%APPDATA%\Code\User\prompts\` — prompts, instructions, and agents only, no skills.

Flatten categories the same way as Claude and Cursor: the directory name must equal the frontmatter `name:`.

```bash
cp -R skills/torrent/qbittorrent-mcp .github/skills/qbittorrent-mcp
```

Agents: VS Code custom agents are **single files**, not folders. Convert each `agents/<name>/AGENT.md` to `.github/agents/<name>.agent.md`:

- frontmatter `description` → `description` (required; trigger phrases drive subagent discovery)
- `metadata.delegates` → `agents: [torrent-subagent, malware-scan-subagent]`
- `metadata.skills` → keep as a body section (VS Code has no `skills:` frontmatter key)
- body → body (system prompt)
- add `tools:` with the minimal set; `user-invocable: false` for subagents

Subagents do not inherit skills — same as Claude. List the skills each agent uses in its body.

MCP: workspace `.vscode/mcp.json`, top key `servers` (not `mcpServers`), each stdio entry needs `"type": "stdio"`:

```json
{
  "servers": {
    "qbittorrent": {
      "type": "stdio",
      "command": "qbittorrent-mcp-rs",
      "args": ["--qbittorrent-host", "127.0.0.1", "--qbittorrent-port", "8080"],
      "env": {}
    }
  }
}
```

`mcp-client-config` holds the full VS Code snippet.

Reload MCP servers after editing `mcp.json` (MCP view → reload, or reload the window). Confirm tools appear in the MCP panel before running download-orchestrator.
