---
name: postiz-free-tier
description: Postiz for free-tier kit — only the channels with free API access.
---

# Postiz — Free-Tier Channels

The same Postiz engine as the full kit, but we only use channels with free official APIs. We **never** fall back to browser automation in this tier.

## Channels available without any payment or approval

### Bluesky 🏆 Easiest
- **Setup time**: 5 min
- **Method**: App password (NOT OAuth)
- **Steps**:
  1. bsky.app → Settings → App Passwords → Add App Password
  2. Name it "Marketing Agent"
  3. Copy the password
  4. In Postiz: Settings → Channels → Add Bluesky
  5. Paste handle (`you.bsky.social`) + app password
- **API limits**: generous. Hundreds of posts/day.
- **Why it's great**: highest engagement rate of any platform right now. AT Protocol is rock-solid.

### Discord 🏆 Easiest
- **Setup time**: 10 min
- **Method**: Bot token
- **Steps**:
  1. discord.com/developers/applications → New Application
  2. Bot tab → Add Bot → Copy token
  3. OAuth2 → URL Generator → scopes: `bot`, perms: Send Messages
  4. Open the URL → invite to your server
  5. In Postiz: Add Discord integration, paste bot token
- **API limits**: very high. Thousands of messages/day per bot.

### Mastodon 🏆 Easiest
- **Setup time**: 15 min
- **Method**: OAuth access token
- **Steps**:
  1. Sign up at an instance (mastodon.social is biggest)
  2. Settings → Development → New Application
  3. Name: "Marketing Agent", scopes: read, write, follow, push
  4. Copy access token
  5. In Postiz: Add Mastodon integration, paste instance URL + token
- **API limits**: varies by instance. Generally 300-1000 posts/day.

### Reddit 🏆 Easy
- **Setup time**: 15 min
- **Method**: OAuth (script app)
- **Steps**:
  1. reddit.com/prefs/apps → "create another app"
  2. Type: script, redirect URI: http://localhost:4200
  3. Copy client_id (under app name) + secret
  4. In Postiz: Add Reddit integration
- **API limits**: 100 requests/minute (Reddit standard). Plenty for posting.

### Slack 🏆 Easy
- **Setup time**: 15 min
- **Method**: Bot token
- **Steps**:
  1. api.slack.com/apps → Create New App
  2. Add scopes: chat:write, channels:read
  3. Install to workspace → copy Bot User OAuth Token
  4. In Postiz: Add Slack integration
- **API limits**: very high

### Tumblr
- **Setup time**: 15 min
- **Method**: OAuth 1.0a
- **Steps**:
  1. tumblr.com/oauth/apps → register
  2. Get consumer key + secret
  3. Complete OAuth flow for access token + secret
  4. In Postiz: Add Tumblr integration
- **API limits**: 250 posts/day, 5000 likes/day

## Channels with free but required app review (1-7 days)

These are still 100% free, but require Meta/Google/Pinterest to approve your app before you can use their API.

### YouTube
- console.cloud.google.com → New project → Enable YouTube Data API v3 → OAuth client
- Personal-use review: usually 1-2 days
- Quota: 10,000 units/day free = ~6 video uploads/day

### Threads
- developers.facebook.com/apps → Create app → Add "Threads" product
- Review: 1-3 days
- Posting limit: ~50 posts/day after approval

### Facebook Pages (if you have a Page)
- Same Meta app as Threads
- Posting via Graph API works for Pages (not personal profiles)
- Review: 1-3 days

### Instagram Business
- Must convert to Business/Creator account first
- Must link to a Facebook Page
- Then same Meta app gives you posting API access
- Review: 1-3 days
- **Not the same as IG personal profile** (which still needs browser + proxies)

### Pinterest
- developers.pinterest.com/apps
- Review: 1-7 days, often longer
- Limits: ~100 pins/day

## Channels NOT in this kit (need $$$)

- **X (Twitter)** — $100/mo Basic tier for write API. Skip.
- **LinkedIn** — Limited free tier, no consistent posting API. Skip.
- **TikTok personal profile** — Requires app review + business verification OR browser automation + proxies.
- **Instagram personal profile** — Same.
- **Facebook personal profile** — Same.

## Postiz API reference

Same as the full kit — base `${POSTIZ_BACKEND_DOMAIN}` (default `http://localhost:4200/api`).

Key endpoints:
```
POST /public/v1/posts        # schedule
GET  /public/v1/posts        # list
DELETE /public/v1/posts/:id  # cancel
GET  /public/v1/integrations # connected channels
```

## Tips

1. **Start with Bluesky + Discord** — these take 15 min total and give you 2 channels immediately.
2. **Submit Meta + Google apps on day 1** — by the time you've drafted a week's content, they'll be approved.
3. **Don't try to be everywhere** — pick 3 channels and do them well. Better engagement than spreading thin.
4. **Engage before posting** — every platform rewards accounts that interact with others. Schedule 10-15 minutes/day of genuine replies.
