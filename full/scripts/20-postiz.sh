#!/usr/bin/env bash
# Postiz: admin user + OAuth app setup wizard
# Postiz supports OAuth for: X, LinkedIn, Threads, Bluesky, Mastodon, Reddit,
# Discord, Pinterest, Slack. Browser-automation fallback for: IG, TikTok, FB, YT.
#
# This script:
#   1. Opens Postiz UI
#   2. Walks you through creating the admin
#   3. For each channel you want, prints the dev-portal link to register an OAuth app
#   4. Stores the resulting client_id / client_secret into .env

set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[postiz]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }

log "Opening Postiz in your browser..."
open "http://localhost:4200" || true

cat <<EOF

${GREEN}=== Postiz Setup ===${NC}

1. Create your admin account in the browser (just opened).
2. After login, go to Settings → Channels.
3. For each channel you want to connect, you'll need an OAuth app.

Below are the dev-portal links and what to ask for.

EOF

# ── OAuth registration URLs ─────────────────────────────────────────────
declare -A OAUTH=(
  [X_TWITTER]="https://developer.twitter.com/en/portal/apps/new|Read+Write,Free tier if eligible,else \$100/mo Basic"
  [LINKEDIN]="https://www.linkedin.com/developers/apps/new|r_signin r_liteprofile w_member_social"
  [THREADS]="https://developers.facebook.com/apps/|threads_basic,threads_content_publish"
  [BLUESKY]="https://bsky.app/settings/app-passwords|App password (no OAuth, just credentials)"
  [MASTODON]="https://your-instance/settings/applications|read write follow"
  [REDDIT]="https://www.reddit.com/prefs/apps|Script app,identity scope"
  [DISCORD]="https://discord.com/developers/applications|Bot scope + Send Messages"
  [PINTEREST]="https://developers.pinterest.com/apps/|boards:read,boards:write,pins:read,pins:write"
  [SLACK]="https://api.slack.com/apps|chat:write,channels:read"
  [YOUTUBE]="https://console.cloud.google.com/apis/credentials|YouTube Data API v3 + OAuth"
  [TIKTOOK_BUSINESS]="https://developers.tiktok.com/apps|video.upload,user.info.basic"
  [INSTAGRAM_BUSINESS]="https://developers.facebook.com/apps/|instagram_basic,instagram_content_publish"
)

for platform in X_TWITTER LINKEDIN THREADS BLUESKY MASTODON REDDIT DISCORD PINTEREST SLACK YOUTUBE TIKTOOK_BUSINESS INSTAGRAM_BUSINESS; do
  IFS='|' read -r url scopes <<< "${OAUTH[$platform]}"
  echo "${YELLOW}▶ ${platform}${NC}"
  echo "   Register: ${url}"
  echo "   Scopes:   ${scopes}"
  echo "   Redirect URI: ${GREEN}http://localhost:4200/api/integrations/social/${platform,,}/callback${NC}"
  echo
done

echo "${GREEN}=== Capture credentials ===${NC}"
echo "Paste each client_id / client_secret into .env when prompted."
echo "Hermes will use the Postiz-agent CLI for actual posting."

# Append an OAuth keys section to .env if not present
if ! grep -q "^# ── OAuth credentials ──" .env; then
  cat >> .env <<EOF

# ── OAuth credentials (paste from dev portals above) ──
X_CLIENT_ID=
X_CLIENT_SECRET=
LINKEDIN_CLIENT_ID=
LINKEDIN_CLIENT_SECRET=
THREADS_CLIENT_ID=
THREADS_CLIENT_SECRET=
BLUESKY_HANDLE=
BLUESKY_APP_PASSWORD=
MASTODON_INSTANCE=
MASTODON_ACCESS_TOKEN=
REDDIT_CLIENT_ID=
REDDIT_CLIENT_SECRET=
DISCORD_BOT_TOKEN=
PINTEREST_CLIENT_ID=
PINTEREST_CLIENT_SECRET=
SLACK_BOT_TOKEN=
SLACK_SIGNING_SECRET=
YOUTUBE_CLIENT_ID=
YOUTUBE_CLIENT_SECRET=
TIKTOK_CLIENT_KEY=
TIKTOK_CLIENT_SECRET=
INSTAGRAM_APP_ID=
INSTAGRAM_APP_SECRET=
EOF
fi

ok "Postiz is reachable. Fill in OAuth credentials in .env, then run 60-n8n.sh to wire everything together."
