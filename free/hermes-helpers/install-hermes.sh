#!/usr/bin/env bash
# Install Hermes Agent on macOS
# Uses the official installer from hermes-agent.nousresearch.com
set -euo pipefail
log() { echo "[hermes] $*"; }

ARCH=$(uname -m)
case "$ARCH" in
  arm64|x86_64) ;;
  *) echo "Unsupported arch: $ARCH"; exit 1 ;;
esac

log "Installing Hermes Agent via official shell installer..."
log "(This sets up uv, Python venv, and the hermes launcher)"
echo

# The official installer from the docs
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash

# Verify
if command -v hermes >/dev/null 2>&1; then
  log ""
  log "✓ Hermes installed: $(hermes --version 2>&1 || echo 'version unknown')"
  log ""
  log "Next steps:"
  log "  1. Run 'hermes setup' to pick your model + provider"
  log "  2. Add your Plus token: 'hermes auth login' or via the setup wizard"
  log "  3. Create a marketing profile:"
  log "       hermes profiles create marketing --model minimax-m3"
  log "       hermes profiles set-token marketing --token <your-plus-token>"
  log ""
  log "Then start Hermes with: hermes --profile marketing"
  log "And paste the contents of FREE_BOOTSTRAP_PROMPT.md as your first message."
else
  log ""
  log "Hermes not in PATH. Try:"
  log "  - Restart your terminal (PATH may need refresh)"
  log "  - Or check ~/.local/bin and ~/Library/Python/*/bin for the binary"
  log "  - Add the right bin dir to your shell rc: export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
