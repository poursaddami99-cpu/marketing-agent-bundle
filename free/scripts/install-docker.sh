#!/usr/bin/env bash
# install-docker.sh — Install Docker Desktop on macOS the right way.
#
# Designed for a FRESH Mac mini M4 (16GB). Idempotent — safe to re-run.
#
# Handles all the gotchas:
#   - Detects Apple Silicon vs Intel
#   - Installs Homebrew if missing
#   - Installs Docker Desktop via brew cask
#   - Handles the "from an unidentified developer" Gatekeeper warning
#   - Starts Docker and waits for the daemon to be ready
#   - Verifies docker compose works
#
# Exit codes:
#   0  Docker installed and running
#   1  Failed (with explanation)

set -euo pipefail

RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; BLUE=$'\033[0;34m'; CYAN=$'\033[0;36m'; NC=$'\033[0m'
log()  { echo "${BLUE}[docker-install]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }
fail() { echo "${RED}[✗]${NC} $*"; }

# ─── Sanity: are we on macOS? ──────────────────────────────────────────
if [[ "$(uname -s)" != "Darwin" ]]; then
  fail "This installer is macOS-only. Detected: $(uname -s)"
  exit 1
fi
ok "Running on macOS"

# ─── Architecture detection ─────────────────────────────────────────────
ARCH="$(uname -m)"
case "$ARCH" in
  arm64)  ok "Architecture: Apple Silicon ($ARCH)";;
  x86_64) ok "Architecture: Intel ($ARCH)";;
  *)      fail "Unsupported architecture: $ARCH"; exit 1;;
esac

# ─── macOS version check ────────────────────────────────────────────────
MACOS_VERSION="$(sw_vers -productVersion 2>/dev/null || echo 'unknown')"
MACOS_MAJOR="$(echo "$MACOS_VERSION" | cut -d. -f1)"
if [[ "$MACOS_MAJOR" -lt 13 ]]; then
  fail "macOS $MACOS_VERSION detected. Need macOS 13 (Ventura) or newer."
  echo "       M4 Macs ship with macOS 14+ — you should be fine. If you see this,"
  echo "       run Software Update from System Settings first."
  exit 1
fi
ok "macOS $MACOS_VERSION"

# ─── Is Docker already installed? ───────────────────────────────────────
if command -v docker >/dev/null 2>&1; then
  DOCKER_VERSION="$(docker --version 2>/dev/null || echo 'unknown')"
  ok "Docker already installed: $DOCKER_VERSION"
else
  log "Docker not found. Installing…"

  # ─── Homebrew ──────────────────────────────────────────────────────────
  if ! command -v brew >/dev/null 2>&1; then
    warn "Homebrew not installed. Installing Homebrew…"
    warn "You'll be prompted for your macOS password (sudo)."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add brew to PATH for this session (Apple Silicon uses /opt/homebrew, Intel uses /usr/local)
    if [[ "$ARCH" == "arm64" ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
      echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    else
      eval "$(/usr/local/bin/brew shellenv)"
      echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
    fi
    ok "Homebrew installed"
  else
    ok "Homebrew present: $(brew --version | head -1)"
  fi

  # ─── Xcode Command Line Tools (needed by Homebrew) ─────────────────────
  if ! xcode-select -p >/dev/null 2>&1; then
    warn "Installing Xcode Command Line Tools…"
    warn "A system dialog will pop up. Click 'Install' and wait."
    xcode-select --install
    # Wait for the install to complete (user has to click through)
    log "Waiting for Xcode CLT install (you may need to click 'Install' in the popup)…"
    for i in {1..60}; do
      if xcode-select -p >/dev/null 2>&1; then
        ok "Xcode CLT installed"
        break
      fi
      sleep 5
    done
    if ! xcode-select -p >/dev/null 2>&1; then
      fail "Xcode CLT install timed out. Run 'xcode-select --install' manually, then re-run."
      exit 1
    fi
  else
    ok "Xcode CLT present"
  fi

  # ─── Install Docker Desktop via Homebrew Cask ──────────────────────────
  log "Installing Docker Desktop (this is ~1GB download, may take a few minutes)…"
  if brew install --cask docker; then
    ok "Docker Desktop installed via Homebrew"
  else
    warn "Homebrew install failed. Falling back to direct download…"
    # Direct download as fallback
    DMG_URL="https://desktop.docker.com/mac/main/$ARCH/Docker.dmg"
    log "Downloading Docker Desktop from $DMG_URL …"
    TMPDIR=$(mktemp -d)
    curl -fL "$DMG_URL" -o "$TMPDIR/Docker.dmg"
    log "Mounting DMG…"
    hdiutil attach "$TMPDIR/Docker.dmg" -quiet
    log "Copying Docker.app to /Applications (requires password)…"
    sudo cp -R "/Volumes/Docker/Docker.app" /Applications/
    hdiutil detach "/Volumes/Docker" -quiet
    ok "Docker.app installed to /Applications"
  fi
fi

# ─── Gatekeeper: allow Docker to run ───────────────────────────────────
# Docker Desktop is sometimes blocked by Gatekeeper on first install.
# Pre-emptively approve it.
if [[ -d "/Applications/Docker.app" ]]; then
  log "Approving Docker.app with Gatekeeper…"
  # This won't fail if already approved
  spctl --assess --verbose /Applications/Docker.app 2>/dev/null || true

  # If quarantined, remove the quarantine attribute
  if xattr -l /Applications/Docker.app 2>/dev/null | grep -q "com.apple.quarantine"; then
    warn "Removing quarantine attribute (will prompt for password)…"
    sudo xattr -dr com.apple.quarantine /Applications/Docker.app || true
    ok "Quarantine removed"
  fi
fi

# ─── Start Docker Desktop ───────────────────────────────────────────────
if ! docker info >/dev/null 2>&1; then
  log "Starting Docker Desktop…"
  open -a Docker

  log "Waiting for Docker daemon to become ready (up to 90s)…"
  log "(Docker Desktop may show a first-run setup dialog — accept defaults)"
  DOCKER_READY=0
  for i in {1..30}; do
    sleep 3
    if docker info >/dev/null 2>&1; then
      DOCKER_READY=1
      break
    fi
    # Print a progress dot every iteration
    printf "."
  done
  echo
  if [[ $DOCKER_READY -eq 1 ]]; then
    ok "Docker daemon is up"
  else
    fail "Docker daemon did not start within 90 seconds."
    echo ""
    echo "${YELLOW}Troubleshooting:${NC}"
    echo "  1. Open Docker Desktop manually from /Applications/Docker.app"
    echo "  2. Accept the service agreement if prompted"
    echo "  3. Wait for the whale icon in the menu bar to stop animating"
    echo "  4. Re-run this script"
    exit 1
  fi
else
  ok "Docker daemon already running"
fi

# ─── Verify docker compose ──────────────────────────────────────────────
log "Verifying docker compose…"
if docker compose version >/dev/null 2>&1; then
  COMPOSE_VER="$(docker compose version)"
  ok "docker compose: $COMPOSE_VER"
else
  fail "docker compose not working. Try: docker compose version"
  exit 1
fi

# ─── Final summary ──────────────────────────────────────────────────────
echo
echo "${GREEN}══════════════════════════════════════════════════════════════════════${NC}"
echo "${GREEN}  Docker is installed and running.${NC}"
echo "${GREEN}══════════════════════════════════════════════════════════════════════${NC}"
echo
echo "  • Docker:        $(docker --version)"
echo "  • Compose:       $(docker compose version)"
echo "  • Architecture:  $ARCH"
echo "  • macOS:         $MACOS_VERSION"
echo "  • RAM available: $(system_profiler SPHardwareDataType 2>/dev/null | awk '/Memory:/ {print $2}')GB"
echo
echo "Test it works:"
echo "  ${CYAN}docker run --rm hello-world${NC}"
echo

ok "Ready to continue with the kit bootstrap."
