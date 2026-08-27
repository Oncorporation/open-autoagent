# Agent and skill catalog

Harness-agnostic source tree for two orchestrators and their subagents.
Canonical format is [agentskills.io](https://agentskills.io): one folder per agent or skill, `AGENT.md` / `SKILL.md` with YAML frontmatter.

Distribute this tree as the **GitHub repository** `Oncorporation/secure-torrent-mcp-agent`, not a zip. Clone it, then copy or symlink into the harness paths in `harness/`. Do not put harness-specific secrets in this tree.

Each skill folder has `SKILL.md`. Keep `PURPOSE.md` as the one-line design note.

## Install from GitHub

The clone is the **source tree** (`$CATALOG`). It is not itself the Hermes/Claude/Grok/Cursor skill directory.

```bash
git clone https://github.com/Oncorporation/secure-torrent-mcp-agent.git ~/src/secure-torrent-mcp-agent
export CATALOG="$HOME/src/secure-torrent-mcp-agent"
test -f "$CATALOG/agents/mcp-install-orchestrator/AGENT.md"
```

SSH: `git clone git@github.com:Oncorporation/secure-torrent-mcp-agent.git ~/src/secure-torrent-mcp-agent`.

Private repo: GitHub must already be authenticated (`gh auth login` or a `GITHUB_TOKEN`) before cloning.

### Hermes (keep category folders)

Full procedure: `agents/mcp-install-orchestrator/references/hermes-install.md`.

```bash
mkdir -p ~/.hermes/skills ~/.hermes/agents
cp -R "$CATALOG/skills/torrent"     ~/.hermes/skills/
cp -R "$CATALOG/skills/malware"     ~/.hermes/skills/
cp -R "$CATALOG/skills/mcp-install" ~/.hermes/skills/
cp -R "$CATALOG/agents/."           ~/.hermes/agents/
```

Symlink instead of copy if you want `git pull` in `$CATALOG` to update Hermes:

```bash
ln -sfn "$CATALOG/skills/torrent"     ~/.hermes/skills/torrent
ln -sfn "$CATALOG/skills/malware"     ~/.hermes/skills/malware
ln -sfn "$CATALOG/skills/mcp-install" ~/.hermes/skills/mcp-install
```

Or point Hermes at the clone and skip the copy:

```yaml
# ~/.hermes/config.yaml
skills:
  external_dirs:
    - /home/YOU/src/secure-torrent-mcp-agent/skills
```

Then start a **new** session (`hermes chat` from `$CATALOG` so `AGENTS.md` loads, or `/reset`) and run `mcp-install-orchestrator` with `harness=hermes`. MCP servers go in `~/.hermes/config.yaml`; keys go in `~/.hermes/.env`.

#### Hermes tap (optional)

A default `hermes skills tap add Oncorporation/secure-torrent-mcp-agent` only sees immediate children of `skills/` (`torrent`, `malware`, `mcp-install`). Those folders have no `SKILL.md`, so the tap will look empty. Add **one tap per category**:

```bash
hermes skills tap add Oncorporation/secure-torrent-mcp-agent
# then set paths in ~/.hermes/skills/.hub/taps.json (or ~/.hermes/.hub/taps.json):
#   {"repo": "Oncorporation/secure-torrent-mcp-agent", "path": "skills/torrent/"}
#   {"repo": "Oncorporation/secure-torrent-mcp-agent", "path": "skills/malware/"}
#   {"repo": "Oncorporation/secure-torrent-mcp-agent", "path": "skills/mcp-install/"}
hermes skills install qbittorrent-mcp
hermes skills install clamav-local
```

Or install one skill by repo path:

```bash
hermes skills install Oncorporation/secure-torrent-mcp-agent/skills/torrent/qbittorrent-mcp
```

Clone + copy (or `external_dirs`) is the supported way to install the whole package.

### Claude / Cursor / Grok / VS Code (flatten)

```bash
# Claude Code — project-local
mkdir -p .claude/skills .claude/agents
for s in "$CATALOG"/skills/*/*; do
  cp -R "$s" ".claude/skills/$(basename "$s")"
done
cp -R "$CATALOG/agents/." .claude/agents/

# Claude Desktop user skills: ~/.claude/skills/<name>/
# Cursor: .cursor/skills/<name>/
# Grok: /home/workdir/.grok/skills/<name>/  (or the Grok user-skills dir)
# VS Code (Copilot): .github/skills/<name>/  (agents become .github/agents/<name>.agent.md — see harness/vscode.md)
```

MCP JSON snippets: `skills/mcp-install/mcp-client-config/references/snippets.md`.

### After clone — MCP runtimes

Skills are instructions. Torrent and scanner **servers** still need Docker or a native install. From a session in `$CATALOG`:

1. Run `mcp-install-orchestrator`.
2. Answer harness, `docker` | `native`, client, scanners.
3. Give every password and API key in the dialog (`agents/mcp-install-orchestrator/references/secrets-dialog.md`).

### Publish this tree to GitHub

The repository is `Oncorporation/secure-torrent-mcp-agent`. From the directory that contains `README.md`, `agents/`, and `skills/`:

```bash
git remote add origin https://github.com/Oncorporation/secure-torrent-mcp-agent.git
git push -u origin main
```

First-time publish of a brand-new repo instead:

```bash
gh repo create Oncorporation/secure-torrent-mcp-agent --private --source . --remote origin --push
```

Do not commit `.env`, Web UI passwords, or `VIRUSTOTAL_API_KEY`.

## Folder list

```
secure-torrent-mcp-agent/
├── README.md
├── AGENTS.md
├── agents/
│   ├── download-orchestrator/          # Agent 1 — find, choose, download, then scan
│   ├── torrent-subagent/               # Subagent — torrent MCP search + download
│   ├── malware-scan-subagent/          # Subagent — AV / malware scan of named files
│   └── mcp-install-orchestrator/       # Agent 2 — install required MCP servers
├── skills/
│   ├── torrent/
│   │   ├── torrent-search-choose/      # Ask user which result; present options
│   │   ├── qbittorrent-mcp/            # qBittorrent Web UI MCP tools
│   │   ├── transmission-mcp/           # Transmission RPC MCP tools
│   │   ├── deluge-mcp/                 # Deluge RPC MCP tools
│   │   └── torrent-index-search/       # Index/search MCPs (not a client)
│   ├── malware/
│   │   ├── scan-orchestrate/           # Which scanners to run, how to report
│   │   ├── clamav-local/               # Local ClamAV MCP (no cloud upload)
│   │   ├── virustotal-lookup/          # VT hash/URL/IP/domain (key + rate limit)
│   │   ├── malware-sandbox/            # Hybrid Analysis / tria.ge / ANY.RUN
│   │   └── abusech-intel/              # URLhaus, MalwareBazaar, ThreatFox
│   └── mcp-install/
│       ├── mcp-server-catalog/         # Which servers this project needs
│       ├── mcp-install-docker/         # Docker / Compose installs
│       ├── mcp-install-native/         # pip / uv / npx / brew / system packages
│       └── mcp-client-config/          # Claude, Cursor, Grok, Hermes MCP JSON
├── workflows/
│   └── download-then-scan.md
└── harness/
    ├── grok.md
    ├── hermes.md
    ├── claude.md
    ├── cursor.md
    └── vscode.md
```

## Wiring

```
User
  │
  ├─ Agent 1  download-orchestrator
  │     ├─ torrent-subagent
  │     │     skills: torrent-search-choose + one client MCP skill
  │     │     (+ torrent-index-search if the client has no search plugins)
  │     └─ malware-scan-subagent
  │           skills: scan-orchestrate + clamav-local and/or virustotal-lookup
  │           optional: malware-sandbox, abusech-intel
  │
  └─ Agent 2  mcp-install-orchestrator
        skills: mcp-server-catalog, mcp-install-docker | mcp-install-native,
                mcp-client-config
```

## Rules

- One skill = one procedure or one MCP family. Do not merge qBittorrent and Transmission into one SKILL.md.
- Client skills document env vars, tool names, and failure modes. They do not replace the running MCP server.
- Torrent skills cover legal distribution only (Linux ISOs, public-domain, content the user is authorized to fetch).
- Scan skills never upload private files to a public sandbox unless the user explicitly opts in.
- Install skills pin repo URLs and distinguish Docker vs native.
- `name` in frontmatter must equal the folder name (kebab-cCursor, or VS Code. Hermes keeps category folders (`~/.hermes/skills/<category>/<name>/`). Hermes MCP is `mcp_servers` in `~/.hermes/config.yaml` — see `agents/mcp-install-orchestrator/references/hermes-install.md`. VS Code MCP is `.vscode/mcp.json` (top key `servers`) — see `harness/vscode
- Flatten category folders when copying into Grok, Claude, or Cursor. Hermes keeps category folders (`~/.hermes/skills/<category>/<name>/`). Hermes MCP is `mcp_servers` in `~/.hermes/config.yaml` — see `agents/mcp-install-orchestrator/references/hermes-install.md`.
