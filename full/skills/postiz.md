---
name: postiz
description: Postiz social scheduling API — OAuth-supported channels and the CLI/agent bridge.
---

# Postiz — Social Media Scheduling

## What it is
[gitroomhq/postiz-app](https://github.com/gitroomhq/postiz-app) (AGPL-3.0). Self-hosted. Uses official platform OAuth — no scraping, no ban risk for these channels.

## Supported channels (official API/OAuth — safe)
- **X (Twitter)** — read + write via OAuth 2.0. **Requires X Basic tier ($100/mo) for full access**, free tier is read-only + limited write (eligibility varies).
- **LinkedIn** — OAuth via Postiz UI. Use `w_member_social` scope.
- **Threads** — Facebook App with `threads_basic` + `threads_content_publish`.
- **Bluesky** — uses app passwords (no OAuth dance). Just a username + app password.
- **Mastodon** — any instance, OAuth tokens from your-instance/settings/applications.
- **Reddit** — script app at reddit.com/prefs/apps.
- **Discord** — bot token with `Send Messages`.
- **Pinterest** — Pinterest app with boards + pins scopes.
- **Slack** — bot token + signing secret.
- **YouTube** — Google Cloud Console OAuth with YouTube Data API v3.

## Channels requiring browser automation (NOT Postiz)
- **Instagram** (personal) — see `browser-stealth` skill + `stealth/orchestrate.py`
- **TikTok** (personal) — same
- **Facebook Pages** (personal profile) — same
- **YouTube** (if no API access) — fallback

## Postiz Public API
Base: `${POSTIZ_BACKEND_DOMAIN}` (default `http://localhost:4200/api`)

### Endpoints
- `GET /public/v1/integrations` — list connected integrations
- `POST /public/v1/posts` — schedule a post
  ```json
  {
    "type": "schedule",
    "date": "2026-08-15T14:00:00Z",
    "posts": [
      {
        "integration": {"id": "IG_INTEGRATION_ID"},
        "value": [{"content": "Hello world", "image": [{"url": "https://..."}]}]
      }
    ]
  }
  ```
- `GET /public/v1/posts` — list scheduled posts
- `DELETE /public/v1/posts/:id` — cancel a scheduled post
- `GET /public/v1/analytics` — per-post engagement

### Auth
Header: `Authorization: ${POSTIZ_API_KEY}` (generate in Postiz UI → Settings → API)

## Postiz Agent CLI (preferred when available)
[gitroomhq/postiz-agent](https://github.com/gitroomhq/postiz-agent) — Claude/Hermes-friendly CLI companion. Install via:
```bash
npm install -g @postiz/agent
postiz-agent auth login
postiz-agent post --channel x --text "Hello world"
```

## Hermes workflow
1. Draft content using the `content-engine` skill (brand-voice aware).
2. Get user approval (human-in-the-loop).
3. Call Postiz API (or CLI) to schedule.
4. For browser-automation channels, delegate to `stealth/orchestrate.py`.
5. Track results in Twenty CRM as Activities.

## Pitfalls
- **X free tier**: As of 2024, you need at least Basic ($100/mo) for write access. Check eligibility — some accounts still qualify for free write.
- **Bluesky app passwords** are different from your account password. Generate at bsky.app/settings/app-passwords.
- **Mastodon** instance URLs must match exactly (e.g., `mastodon.social` not `https://mastodon.social/`).
- **YouTube** uploads require the `youtube.upload` scope, which needs Google's verification (24-48h).
- **Threads** requires a Facebook App with `threads_*` products added — not enabled by default.
