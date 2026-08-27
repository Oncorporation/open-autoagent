# Install this catalog on Hermes Agent

Target: [Nous Research Hermes Agent](https://github.com/NousResearch/hermes-agent).
Config lives under `~/.hermes/` (or `$HERMES_HOME`). Skills take effect in a **new session** (`hermes chat` or `/reset`). Do not write API keys into this catalog.

This file is the Hermes path for `mcp-install-orchestrator`. Run the question-and-answer dialog in `AGENT.md` first (`harness=hermes`). Then follow the steps below.

## 0. Prerequisites

Hermes itself is not this catalog. If `hermes` is missing:

```bash
# Linux / macOS / WSL2
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
source ~/.bashrc   # or ~/.zshrc
hermes doctor
```

Windows native: `iex (irm https://hermes-agent.nousresearch.com/install.ps1)` — data dir is `%LOCALAPPDATA%\hermes`.

Need on PATH for torrent/scanner MCPs: `docker` (if mode=docker) or `uv` / `npx` / the client binary (if mode=native). Confirm in dialog question 4.

Optional MCP extra if an old install skipped it:

```bash
cd ~/.hermes/hermes-agent && uv pip install -e ".[mcp]"
```

## 1. Clone the GitHub repository

Install from git, not a zip. The repo is `Oncorporation/secure-torrent-mcp-agent` (see the catalog `README.md`).

The clone is the **source tree**, not a Hermes plugin. Do **not** clone straight into `~/.hermes/skills/` — repo root is `agents/`, `skills/`, `harness/`, `workflows/`. Hermes only auto-loads `SKILL.md` under `~/.hermes/skills/<category>/<name>/`.

Recommended layout:

| What | Path |
|---|---|
| Git remote | `https://github.com/Oncorporation/secure-torrent-mcp-agent` |
| Clone (`$CATALOG`) | `~/src/secure-torrent-mcp-agent` (or any writable dir) |
| Hermes skills (after copy/symlink) | `~/.hermes/skills/{torrent,malware,mcp-install}/` |
| Hermes agents (after copy) | `~/.hermes/agents/<name>/` |
| Hermes MCP + secrets | `~/.hermes/config.yaml` and `~/.hermes/.env` |

```bash
git clone https://github.com/Oncorporation/secure-torrent-mcp-agent.git "$HOME/src/secure-torrent-mcp-agent"
export CATALOG="$HOME/src/secure-torrent-mcp-agent"
test -f "$CATALOG/agents/mcp-install-orchestrator/AGENT.md"
test -f "$CATALOG/agents/mcp-install-orchestrator/references/hermes-install.md"
```

`$HOME/src` is a convention. What matters is `$CATALOG` contains `agents/` and `skills/`.

A default `hermes skills tap add Oncorporation/secure-torrent-mcp-agent` does **not** install this package: tap discovery only looks for `SKILL.md` one level under `skills/`, and this repo nests `skills/<category>/<name>/`. Use copy, symlink, `skills.external_dirs`, or one tap path per category (`skills/torrent/`, `skills/malware/`, `skills/mcp-install/`). Details in the catalog `README.md`.

Windows native: clone to `%USERPROFILE%\src\secure-torrent-mcp-agent`, then copy into `%LOCALAPPDATA%\hermes\skills\` keeping the category folders.

## 2. Install skills (keep category folders)

Hermes discovers `SKILL.md` under `~/.hermes/skills/`. Unlike Grok/Claude/Cursor, **do not flatten**. Official layout is `~/.hermes/skills/<category>/<skill-name>/`.

### Option A — copy (default)

```bash
mkdir -p ~/.hermes/skills ~/.hermes/agents
cp -R "$CATALOG/skills/torrent"     ~/.hermes/skills/
cp -R "$CATALOG/skills/malware"     ~/.hermes/skills/
cp -R "$CATALOG/skills/mcp-install" ~/.hermes/skills/
```

Result:

```
~/.hermes/skills/torrent/qbittorrent-mcp/SKILL.md
~/.hermes/skills/torrent/transmission-mcp/SKILL.md
~/.hermes/skills/torrent/deluge-mcp/SKILL.md
~/.hermes/skills/torrent/torrent-search-choose/SKILL.md
~/.hermes/skills/torrent/torrent-index-search/SKILL.md
~/.hermes/skills/malware/scan-orchestrate/SKILL.md
~/.hermes/skills/malware/clamav-local/SKILL.md
~/.hermes/skills/malware/virustotal-lookup/SKILL.md
~/.hermes/skills/malware/malware-sandbox/SKILL.md
~/.hermes/skills/malware/abusech-intel/SKILL.md
~/.hermes/skills/mcp-install/mcp-server-catalog/SKILL.md
~/.hermes/skills/mcp-install/mcp-install-docker/SKILL.md
~/.hermes/skills/mcp-install/mcp-install-native/SKILL.md
~/.hermes/skills/mcp-install/mcp-client-config/SKILL.md
```

### Option B — symlink (stay in sync with the repo)

```bash
mkdir -p ~/.hermes/skills
ln -sfn "$CATALOG/skills/torrent"     ~/.hermes/skills/torrent
ln -sfn "$CATALOG/skills/malware"     ~/.hermes/skills/malware
ln -sfn "$CATALOG/skills/mcp-install" ~/.hermes/skills/mcp-install
```

### Option C — external dir (no copy)

Add to `~/.hermes/config.yaml`:

```yaml
skills:
  external_dirs:
    - /path/to/secure-torrent-mcp-agent/skills
```

Hermes still expects `SKILL.md` two levels down (`<category>/<name>/SKILL.md`). That matches this catalog.

### Option D — CLI per skill (optional)

```bash
hermes skills install "$CATALOG/skills/torrent/qbittorrent-mcp"
# or from chat: /skills install /path/to/SKILL.md --name qbittorrent-mcp
hermes skills list
```

Hub ids (`official/...`) do **not** contain this catalog. Use A–C for the whole package.

Frontmatter already has `name` + `description` (agentskills.io). Hermes-only extras go under `metadata.hermes` later (`tags`, `category`). Do not rename folders.

## 3. Install agents

Hermes loads project `AGENTS.md` when you start a session inside a repo. It does not auto-scan a global agents registry. Still copy the four agent folders so slash/context and `manifest.json` stay together:

```bash
mkdir -p ~/.hermes/agents
cp -R "$CATALOG/agents/download-orchestrator"    ~/.hermes/agents/
cp -R "$CATALOG/agents/torrent-subagent"         ~/.hermes/agents/
cp -R "$CATALOG/agents/malware-scan-subagent"    ~/.hermes/agents/
cp -R "$CATALOG/agents/mcp-install-orchestrator" ~/.hermes/agents/
```

`manifest.json` is Hermes-facing metadata (`name`, `role`, `skills`, `harnesses`). No secrets in the manifest.

To make the orchestrators first-class in a session:

```bash
cd "$CATALOG"
hermes chat
```

That loads the repo-root `AGENTS.md`. Ask: “run mcp-install-orchestrator” or “run download-orchestrator”.

## 4. Install torrent + scanner runtimes

Same as every other harness. After dialog answers 2–15:

- `docker` → skill `mcp-install-docker` (compose in `~/mcp-torrent` or the path from question 3)
- `native` → skill `mcp-install-native`

MCP **stdio** processes are children of Hermes. Prefer host `uvx` / `npx` / `qbittorrent-mcp-rs` even when qBittorrent/ClamAV run in Docker. Point host env at `127.0.0.1` plus the published port.

## 5. Wire MCP into Hermes

Hermes reads `mcp_servers` in `~/.hermes/config.yaml`. Secrets belong in `~/.hermes/.env` (`hermes config set KEY value` routes keys there).

### CLI (preferred)

After dialog confirmation (question 17):

```bash
# qBittorrent (pick the binary you actually installed)
hermes mcp add qbittorrent --command qbittorrent-mcp-rs --args \
  --qbittorrent-host 127.0.0.1 --qbittorrent-port 8080 \
  --qbittorrent-username admin --qbittorrent-password CHANGE_ME

# Transmission
hermes mcp add transmission --command uvx --args transmission-mcp
hermes config set TRANSMISSION_URL http://127.0.0.1:9091
hermes config set TRANSMISSION_USER CHANGE_ME
hermes config set TRANSMISSION_PASS CHANGE_ME

# Index search (if dialog said yes)
hermes mcp add torrent-search --command uvx --args torrent-search-mcp --mode stdio

# VirusTotal (only if VIRUSTOTAL_API_KEY was collected)
hermes mcp add virustotal --command npx --args -y @burtthecoder/mcp-virustotal
hermes config set VIRUSTOTAL_API_KEY CHANGE_ME
```

`--args` consumes the rest of argv — put it last. Replace `CHANGE_ME` with dialog answers; do not commit those values.

HTTP/SSE MCP (only if a server was started in HTTP mode):

```bash
hermes mcp add transmission-http --url http://127.0.0.1:8000/mcp
```

### YAML equivalent

Merge; do not wipe unrelated servers.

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
  transmission:
    command: uvx
    args: ["transmission-mcp"]
    env:
      TRANSMISSION_URL: "http://127.0.0.1:9091"
      TRANSMISSION_USER: "${TRANSMISSION_USER}"
      TRANSMISSION_PASS: "${TRANSMISSION_PASS}"
  torrent-search:
    command: uvx
    args: ["torrent-search-mcp", "--mode", "stdio"]
  virustotal:
    command: npx
    args: ["-y", "@burtthecoder/mcp-virustotal"]
    env:
      VIRUSTOTAL_API_KEY: "${VIRUSTOTAL_API_KEY}"
```

`${VAR}` and `${env:VAR}` both expand from `~/.hermes/.env`.

### Manage

```bash
hermes mcp list
hermes mcp test qbittorrent
hermes mcp configure qbittorrent   # optional tool filter
hermes mcp remove unused-name
```

## 6. Smoke

New session (required):

```bash
hermes skills list | egrep 'qbittorrent|clamav|mcp-install|torrent-search'
hermes mcp list
hermes mcp test qbittorrent
hermes chat -q "list torrent MCP tools and ping clamd if present"
```

In chat: `/skills` then `/qbittorrent-mcp` or ask “use download-orchestrator”.

Expect: torrent add/list tools; ClamAV and/or VirusTotal only if those servers were installed. If tools are missing, the YAML was not loaded or the stdio command exited — run the same `command` + `args` in a terminal.

## 7. Orchestrator output fields (Hermes)

Fill the AGENT.md output block with:

```
harness: hermes
config_path: ~/.hermes/config.yaml
skills_path: ~/.hermes/skills/{torrent,malware,mcp-install}/
agents_path: ~/.hermes/agents/
secrets_path: ~/.hermes/.env
next_reload: new hermes chat session or /reset
```

## Stop / don't

- Do not flatten skill categories into `~/.hermes/skills/<name>/` (Grok/Claude/Cursor only).
- Do not put passwords in `manifest.json` or this catalog.
- Do not claim MCP works if `hermes mcp test` fails.
- Do not install a sandbox MCP without the matching key from the dialog.
- Hub `hermes skills install official/...` is unrelated to this package.
