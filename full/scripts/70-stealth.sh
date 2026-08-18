#!/usr/bin/env bash
# browser-stealth: install browser-use + patchright + fingerprint DB.
# This sets up the platform for automating IG/TikTok/FB/YouTube via the browser
# while minimizing detection risk. See docs/ANTIBAN.md for the full protocol.
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[stealth]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }

# Create a python venv for the browser-automation pieces
log "Creating Python venv for browser automation..."
python3 -m venv "$KIT_ROOT/.venv"
source "$KIT_ROOT/.venv/bin/activate"

log "Installing browser-use..."
pip install --upgrade pip wheel
pip install browser-use
playwright install chromium

log "Installing Patchright (the undetectable Playwright fork)..."
pip install patchright
patchright install chromium

# Check for proxy config
if grep -q "^PROXY_LIST=" "$KIT_ROOT/.env"; then
  proxy_val=$(grep '^PROXY_LIST=' "$KIT_ROOT/.env" | cut -d= -f2-)
  if [[ -z "$proxy_val" ]]; then
    warn "PROXY_LIST is empty. Browser automation will use your home IP — HIGH ban risk."
    warn "Sign up for residential proxies (IPRoyal, Bright Data) and add to .env as comma-separated http://user:pass@host:port"
  fi
fi

log "Generating fingerprint profiles..."
mkdir -p "$KIT_ROOT/stealth/fingerprint_profiles"
python3 "$KIT_ROOT/stealth/fingerprint_profiles/generate.py"

ok "Browser-stealth module installed"
log "Read docs/ANTIBAN.md before enabling any browser-automated channel."
