# Workflow — download then scan

1. If torrent or scanner MCP tools are missing, run `mcp-install-orchestrator` first. Complete the question-and-answer dialog (harness, Docker vs native, client, ClamAV, VirusTotal and other keys). Write harness config (`mcp-client-config`), then reload the client.
2. User asks to fetch an authorized file (Linux ISO, public-domain, or other content they may fetch).
3. `download-orchestrator` captures query, dest, client preference, and scan policy.
4. Orchestrator starts `torrent-subagent`.
5. Subagent searches (client plugins or `torrent-index-search`), presents options (`torrent-search-choose`), waits for a choice, adds one torrent, polls for a local path.
6. Orchestrator starts `malware-scan-subagent` with those paths and the policy.
7. Scanner hashes, runs ClamAV, optional hash-cloud, optional sandbox.
8. Orchestrator returns one combined result. Residual risk stays `unknown` when engines were skipped.

Do not skip the choose step. Do not scan a directory the user did not name. Do not mark a file safe when ClamAV never ran.
