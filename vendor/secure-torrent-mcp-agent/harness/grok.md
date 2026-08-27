# Grok

Skills live in `/home/workdir/.grok/skills/<skill-name>/SKILL.md` (user skills) or project copies.

This catalog uses category folders. When copying into Grok, flatten so the directory name equals `name:`:

```
cp -R skills/torrent/qbittorrent-mcp /home/workdir/.grok/skills/qbittorrent-mcp
```

Grok skill `name` must match the directory name. Agents are not a first-class Grok folder; load `agents/*/AGENT.md` as project instructions or as skills named after the agent.

MCP servers are configured in the Grok client MCP settings (stdio command + env), not inside the skill folder. Use snippets from `skills/mcp-install/mcp-client-config/references/snippets.md`.

After reload:

```
grok-mcp check
grok-mcp ls --query torrent
```
