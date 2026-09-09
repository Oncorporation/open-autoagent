#!/bin/bash
# Launcher for local Harbor tasks (WSL -> Windows-native Docker Desktop).
#
# Robustness rules learned the hard way:
#   * Always install the WSL->Win docker shim from the repo copy into a
#     fixed, Windows-visible PATH dir (never hard-code a stale /tmp path).
#   * Source the repo .env so LLM_PROVIDER / LLM_BASE_URL / MODEL are set
#     (harbor runs the agent in-process; os.getenv does NOT read .env).
#   * TMPDIR must be a Windows-visible mount dir so Harbor's temp compose
#     files are readable by the Windows docker CLI.
set -euo pipefail

REPO=/mnt/d/projects/open-autoagent
SRC_SHIM="$REPO/setup/wsl-docker-bridge/docker"     # source of truth (in git)
SHIM_DIR=/mnt/d/tmp/harbin                          # Windows-visible, on PATH
mkdir -p "$SHIM_DIR"
if [ -f "$SRC_SHIM" ]; then
  cp "$SRC_SHIM" "$SHIM_DIR/docker"
fi
chmod +x "$SHIM_DIR/docker"

cd "$REPO"
if [ -f .env ]; then set -a; . ./.env; set +a; fi
export LLM_PROVIDER="${LLM_PROVIDER:-ollama}"
export MODEL="${MODEL:-qwen3.8:27b-mtp-q8_0}"
export LLM_BASE_URL="${LLM_BASE_URL:-http://192.168.1.41:11434}"
export OLLAMA_API_BASE="${OLLAMA_API_BASE:-$LLM_BASE_URL}"
export API_KEY="${API_KEY:-ollama}"   # Ollama ignores it; keeps the client happy
# Keep the Ollama model warm: a cold 27B GGUF load can cost minutes of the
# episode budget before the first token (keep_alive=2h holds it resident).
curl -s --max-time 180 "$OLLAMA_API_BASE/api/chat" -d "{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"ping\"}],\"stream\":false,\"keep_alive\":\"2h\",\"options\":{\"num_predict\":2}}" >/dev/null 2>&1 || true

export SHIM_DIR
export PATH="$SHIM_DIR:$PATH"
JOB="${1:?usage: run_task.sh <job-name> [extra harbor args]}"
export SHIM_LOG="$SHIM_DIR/shim-$JOB.log"
: > "$SHIM_LOG"
export TMPDIR=/mnt/d/tmp/harbor
export TMP=/mnt/d/tmp/harbor
mkdir -p "$TMPDIR"
# WSL strips env vars for Windows processes unless named in WSLENV.
# The docker shim execs Windows docker.exe/compose.exe, so Harbor's compose
# vars must be listed here (the shim also re-injects them via --env-file;
# WSLENV is the belt-and-braces path).
export WSLENV="CONTEXT_DIR:u:MAIN_IMAGE_NAME:u:PREBUILT_IMAGE_NAME:u:EGRESS_CONTROL_SIDECAR_IMAGE_NAME:u:EGRESS_CONTROL_INITIAL_NETWORK_MODE:u:EGRESS_CONTROL_INITIAL_ALLOWED_HOSTS:u:CPUS:u:MEMORY:u:VERIFIER_LOGS:u:AGENT_LOGS:u:ARTIFACTS"
export PYTHONPATH="$REPO"

# TASK (env) selects the local task; default is the slate bridge.
TASK="${TASK:-slate-to-composer}"
shift
uv run harbor run -p tasks/ --include-task-name "$TASK" -l 1 -n 1 \
  --agent-import-path agent:AutoAgent -o jobs --job-name "$JOB" "$@" \
  > run-slate.log 2>&1
