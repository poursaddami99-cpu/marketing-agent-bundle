#!/usr/bin/env bash
# Install the postiz-agent CLI globally so Hermes can drive Postiz without
# crafting raw HTTP requests.
#
# This is optional — Hermes can use the Postiz REST API directly. But the CLI
# is friendlier when scripting.
set -euo pipefail
log() { echo "[postiz-agent] $*"; }

if command -v npm >/dev/null 2>&1; then
  log "Installing @postiz/agent via npm..."
  npm install -g @postiz/agent
  log "Done. Run 'postiz-agent --help' to see commands."
else
  log "npm not found. Install Node.js first: brew install node"
  log "Then re-run this script."
  exit 1
fi
