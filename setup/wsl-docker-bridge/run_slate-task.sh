#!/bin/bash
# DEPRECATED — the old slate launcher had a stale SHIM path. The robust
# launcher (self-installs the shim, sources .env for LLM vars) is run_task.sh.
# This wrapper preserves the old `run_slate.sh <job>` invocation:
exec "$(dirname "$0")/run_task.sh" "${@}"
