# Hermes

Nous Research Hermes Agent. Home: `~/.hermes/` (Windows native: `%LOCALAPPDATA%\hermes`).

Full package install for this catalog: `agents/mcp-install-orchestrator/references/hermes-install.md`.

Clone `https://github.com/Oncorporation/secure-torrent-mcp-agent` to a source dir such as `~/src/secure-torrent-mcp-agent`. Do not clone into `~/.hermes/skills/`. Then copy or symlink `skills/{torrent,malware,mcp-install}` as below. Catalog `README.md` has the GitHub install section.

## Skills

Keep category folders (do not flatten):

```
skills/torrent/*     → ~/.hermes/skills/torrent/<name>
skills/malware/*     → ~/.hermes/skills/malware/<name>
skills/mcp-install/* → ~/.hermes/skills/mcp-install/<name>
```

```bash
cp -R "$CATALOG/skills/torrent"     ~/.hermes/skills/
cp -R "$CATALOG/skills/malware"     ~/.hermes/skills/
cp -R "$CATALOG/skills/mcp-install" ~/.hermes/skills/
```

Or point `skills.external_dirs` at the cloned repo's `skills` directory in `~/.hermes/config.yaml`.

Hub installs (`hermes skills install official/...`) are not this package. Local copy / symlink / external_dirs are.

New session or `/reset` after copy. `hermes skills list` should show the kebab names.

Add Hermes-only extras later under frontmatter `metadata.hermes` (tags, category). Keep `name` and `description` compatible with agentskills.io.

## Agents

Copy `agents/*` from the repo to `~/.hermes/agents/` (`AGENT.md` + `manifest.json`).

Start `hermes chat` from the repo root so project `AGENTS.md` loads. Ask for `mcp-install-orchestrator` or `download-orchestrator`.

## MCP

stdio/HTTP blocks use the same commands as Claude. Register with:

```bash
hermes mcp add <name> --command <cmd> --args <args...>
hermes mcp add <name> --url http://127.0.0.1:8000/mcp
hermes mcp list
hermes mcp test <name>
```

Or merge `mcp_servers:` into `~/.hermes/config.yaml`. Secrets: `hermes config set KEY value` → `~/.hermes/.env`. See `mcp-client-config/references/snippets.md`.
