# Agents

Each agent folder is portable. Minimum file is `AGENT.md`. Optional `manifest.json` can be added later for Hermes registry.

## download-orchestrator

Top-level agent. Does not call torrent or scanner MCP tools itself.

1. Confirm the user request (what to fetch, save path, legal/authorized use).
2. Delegate to `torrent-subagent`. Expect a clarification loop (options presented, user picks).
3. Receive download path(s) and torrent identity (hash, name, save_path).
4. Delegate to `malware-scan-subagent` with those exact paths.
5. Return a single report: chosen torrent, download status, scan verdicts, residual risk.

Does not install MCP servers. If tools are missing, tell the user to run `mcp-install-orchestrator`.

## torrent-subagent

Talks to torrent MCP servers. Must ask before adding a torrent when more than one plausible hit exists.

Input: search query, optional category, preferred client (qBittorrent default).
Output: selected item, magnet/URL used, torrent hash, local save path, client used.

Skills to attach: `torrent-search-choose`, then exactly one of `qbittorrent-mcp` / `transmission-mcp` / `deluge-mcp`. Add `torrent-index-search` when the client has no search plugins.

## malware-scan-subagent

Does not search or download. Only scans paths the orchestrator names.

Input: file or directory paths, scan policy (local-only vs cloud hash vs upload).
Output: per-file verdict, engines used, hashes, what was *not* scanned and why.

Skills to attach: `scan-orchestrate` plus available engines. Prefer `clamav-local` first. Use `virustotal-lookup` on hashes, not raw private files, unless the user opts in. Sandbox/abuse.ch only when requested.

## mcp-install-orchestrator

Separate agent. Installs and wires MCP servers for the two workflows above.

Walk Docker **or** native. Collect harness, client, scanners, passwords, and API keys through a question-and-answer dialog before writing config. Never invent keys. Skip a server if its key is missing.

Input: target harness (grok | hermes | claude | cursor), install mode (docker | native), which clients/scanners.
Output: running servers, env vars set (names only in this repo), client config snippets written, smoke-test notes.

Skills to attach: `mcp-server-catalog`, `mcp-install-docker` or `mcp-install-native`, `mcp-client-config`.
Secret prompt table: `agents/mcp-install-orchestrator/references/secrets-dialog.md`.
Hermes package install: `agents/mcp-install-orchestrator/references/hermes-install.md`.
