#!/usr/bin/env bash
# Postiz (Free Tier): admin setup + OAuth walkthrough for FREE platforms only.
# Skips: X (paid), Mailcow (domain), LinkedIn (limited free).
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[postiz]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }

log "Opening Postiz in your browser..."
open "http://localhost:4200" || true

cat <<EOF

${GREEN}=== Postiz Setup (Free Tier) ===${NC}

1. Create your admin account in the browser.
2. After login, go to Settings → Channels.

${YELLOW}── 🏆 TIER 1: No approval needed (do these first!) ──${NC}

  ⏎  BLUESKY (5 min)
     • Go to https://bsky.app/settings/app-passwords
     • Click "Add App Password" → name it "Marketing Agent"
     • Copy the app password (NOT your account password)
     • In Postiz, add Bluesky integration, paste handle + app password

  ⏎  DISCORD (10 min)
     • Go to https://discord.com/developers/applications
     • New Application → name it "Marketing Agent"
     • Bot tab → Add Bot → Copy the bot token
     • OAuth2 → URL Generator → scopes: bot → permissions: Send Messages
     • Open the URL, invite the bot to your server
     • In Postiz, add Discord integration with the bot token

  ⏎  MASTODON (15 min)
     • Sign up at an instance (mastodon.social is biggest; or pick one you like)
     • Settings → Development → New Application
     • Name: "Marketing Agent"  Scopes: read, write, follow, push
     • Copy the access token
     • In Postiz, add Mastodon integration with the instance URL + access token

  ⏎  REDDIT (15 min)
     • Go to https://www.reddit.com/prefs/apps
     • Click "create another app" → type "script"
     • Redirect URI: http://localhost:4200
     • Copy client_id (under app name) + secret
     • In Postiz, add Reddit integration

  ⏎  SLACK (15 min)
     • Go to https://api.slack.com/apps → Create New App
     • Add scopes: chat:write, channels:read
     • Install to workspace, copy Bot User OAuth Token

  ⏎  TUMBLR (15 min)
     • Register at https://www.tumblr.com/oauth/apps
     • Get OAuth consumer key + secret
     • Then complete the OAuth flow to get an access token + secret
     • In Postiz, add Tumblr integration

${YELLOW}── ⚡ TIER 2: Free but needs app review (1-7 days) ──${NC}

  • YOUTUBE  → https://console.cloud.google.com → enable YouTube Data API v3
  • THREADS  → https://developers.facebook.com/apps → add Threads product
  • FACEBOOK PAGES → same Meta app as Threads
  • INSTAGRAM BUSINESS → convert to Business account + link to FB Page
  • PINTEREST → https://developers.pinterest.com/apps/

  All of these require a 1-7 day app review but are 100% free.

${RED}── ❌ SKIPPED in free tier (need $$$) ──${NC}

  • X (Twitter) — requires \$100/mo Basic tier
  • LinkedIn — limited free tier, no consistent write access
  • TikTok personal, IG personal profile, FB personal profile
    — these need browser automation + residential proxies (see full kit)

EOF

ok "Postiz is reachable. Fill in OAuth credentials in .env, then run 60-n8n.sh to wire everything together."
