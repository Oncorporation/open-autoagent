#!/usr/bin/env bash
# Harness run script: agent.py against a task, -n 1 (locked). Usage: run-task.sh <job-name>
set -u
cd /mnt/d/projects/open-autoagent

export LLM_PROVIDER=ollama
export MODEL=qwen3.8:27b-mtp-q8_0
export LLM_BASE_URL=http://192.168.1.41:11434
export OLLAMA_API_BASE=http://192.168.1.41:11434
export PYTHONPATH=/mnt/d/projects/open-autoagent
# WSL strips env vars for Windows processes unless named in WSLENV.
# The docker shim execs Windows docker.exe, so Harbor's compose vars must be listed.
export WSLENV="CONTEXT_DIR:u:MAIN_IMAGE_NAME:u:PREBUILT_IMAGE_NAME:u:EGRESS_CONTROL_SIDECAR_IMAGE_NAME:u:EGRESS_CONTROL_INITIAL_NETWORK_MODE:u:EGRESS_CONTROL_INITIAL_ALLOWED_HOSTS:u:CPUS:u:MEMORY:u:VERIFIER_LOGS:u:AGENT_LOGS:u:ARTIFACTS"
# D:\tmp used to be a broken junction (I/O errors both sides) — repaired on
# 2026-09-08. Keep compose temp files on NTFS under /mnt/d/tmp/harbor, and
# re-verify with `mktemp /mnt/d/tmp/harbor/probe.XXX` (I/O error = broken
# again) before a run if harbor dies with "path specified" errors.
export TMPDIR=/mnt/d/tmp/harbor

JOB_NAME="$1"
rm -rf "jobs/${JOB_NAME}"

uv run harbor run -p tasks/ --task choose-before-add -l 1 -n 1 \
  --agent agent:AutoAgent -o jobs --job-name "${JOB_NAME}"
echo "HARBOR_EXIT:$?"
