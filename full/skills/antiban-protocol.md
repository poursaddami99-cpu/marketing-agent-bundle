---
name: antiban-protocol
description: Comprehensive anti-ban protocol — fingerprinting, warmup, rate limits, proxy rotation, human-like behavior. Read this before enabling any browser-automated channel.
---

# Anti-Ban Protocol

This is the full runbook for keeping accounts alive when automating social platforms. It expands on `browser-stealth` skill with operational detail.

## Why This Matters

Every major platform has sophisticated bot detection:
- **Instagram/Meta** — uses ML on behavior, fingerprint, network
- **TikTok/ByteDance** — same plus device attestation
- **X** — behavioral heuristics + rate limits
- **YouTube/Google** — fingerprint + device attestation via SafetyNet

Bans range from:
- **Shadow ban** (posts invisible to non-followers) — recoverable by reducing activity
- **Action block** (can't post/like/DM for hours/days) — temporary
- **Account suspension** (login required, ID upload) — hard to recover
- **Permanent ban** — rare but happens, especially for repeat offenders

## The 5 Layers of Anti-Ban

### Layer 1: Network
- **Residential proxies only** (datacenter IPs = instant flag on IG/TikTok)
- One proxy IP per account (sticky session)
- Proxy geo should match account's stated location
- DNS leak protection (Patchright handles this)

### Layer 2: Device Fingerprint
- Realistic Chrome UA matching OS (Mac, not Windows)
- Screen resolution matching a real Mac
- Timezone + locale matching proxy geo
- WebGL renderer should be plausible (Apple M-series, not generic)
- Patchright patches the standard automation tells

### Layer 3: Account History
- Account must be at least 14 days old before posting (Instagram), 7 (TikTok)
- Profile photo + bio + at least one post BEFORE starting automation
- Follow some accounts, like some posts, in the warmup window
- Don't immediately post on day 1 of automation

### Layer 4: Behavior
- Variable timing (not exactly 5min apart)
- Human-like mouse paths (Bezier, not straight)
- Realistic scroll patterns
- Occasional "idle" time
- Don't post at the same time every day

### Layer 5: Content
- Don't post identical content across platforms (use platform-specific rewrites)
- Don't use the same 30 hashtags every post
- Vary the post length
- Mix media types (image, video, carousel, text-only)

## Account Warmup Schedule

| Platform | Phase 1 (view only) | Phase 2 (1 post/day) | Phase 3 (2 posts/day) | Phase 4 (full) |
|---|---|---|---|---|
| Instagram | days 1-3 | days 4-7 | days 8-14 | day 15+ |
| TikTok | days 1-2 | days 3-5 | days 6-10 | day 11+ |
| Facebook | days 1-5 | days 6-10 | days 11-20 | day 21+ |
| YouTube | days 1-7 | days 8-14 | days 15-30 | day 31+ |

Implemented in `stealth/platform_warmup.py`. Hermes calls `WarmupScheduler(account_created_at=...)` before any post.

## Daily Activity Budget

A "real power user" might do this on Instagram in a day:
- 2-3 posts
- 100-200 likes
- 30-50 follows
- 20-40 DMs
- 50-100 stories viewed
- 5-10 comments

A bot typically does:
- 50 posts
- 1000 likes
- 200 follows
- 100 DMs
- 0 stories viewed (no real browsing)
- 0 comments

The bot pattern is recognizable by:
- High action rate with no browsing
- All actions clustered in time
- Same set of hashtags / same content
- No engagement back (only outbound)

`antiban_engine.PLATFORM_RATES` enforces conservative limits.

## Proxy Strategy

| Scenario | Proxy behavior |
|---|---|
| Single account, low volume | One sticky residential IP for the account's lifetime |
| Multiple accounts, same platform | One sticky IP per account (different accounts = different IPs) |
| Cross-platform (one brand, 5 accounts) | Same IP across accounts if from same location, different IPs if geo-diverse |

Avoid:
- Rotating mid-session (looks like stolen cookie)
- Mixing proxy types (residential + datacenter on same account)
- Using public/free proxies (already on blocklists)

## Detection Response Protocol

When you spot a detection signal:

1. **CAPTCHA / challenge page**: 
   - Screenshot the page
   - Stop the current session
   - Save the screenshot to `stealth/screenshots/DETECT_<platform>_<account>_<timestamp>.png`
   - **Do not** attempt to solve the CAPTCHA automatically — manual human only
   - Wait 24-48 hours before retrying
   - Reduce subsequent activity by 50% for the next week

2. **"Suspicious activity" warning**:
   - Stop all automation on this account for 24 hours
   - Manually browse the platform for 15-30 min (acts as "proof of humanity")
   - Resume at 50% of previous rate

3. **Posts not appearing / shadow ban**:
   - Check if hashtags are blocked (search the hashtag from a different account)
   - Reduce post frequency to 1/day for 1 week
   - Don't repeat the exact same content

4. **Login required / session expired**:
   - Manually log in via browser (not the automation)
   - Save new cookies via the UI
   - Resume automation (Hermes will pick up new cookies)

5. **Permanent ban**:
   - Stop. Don't appeal (rarely works).
   - Start a new account with a different email + phone + fingerprint profile.
   - Wait 30+ days before connecting any automation to the new account.

## Monitoring

Track per-account:
- Posts sent / day
- Detection events
- Engagement rate (likes + comments + shares / impressions)

A sudden drop in engagement rate = likely shadow ban.
A sudden increase in detection events = rate is too high.

## Hermes Decision Tree

```
User: "Post this to Instagram"
Hermes:
  1. Load account metadata from Twenty CRM (created_at, last_post_at, detection_count)
  2. WarmupScheduler(account_created_at).is_warmed_up_for("instagram", "post")?
     - No → "Account needs X more days of warmup. Posting would risk a ban. Options:
            (a) wait, (b) post to a different account, (c) accept risk and post anyway"
  3. Rate check (PLATFORM_RATES) → under limit?
     - No → "Hit daily limit. Posting would risk flag. Wait until tomorrow or post to another account."
  4. Execute via stealth/orchestrate.py with:
     - Stable fingerprint profile (assign_fingerprint)
     - Restored cookies (load_session)
     - Human-like timing (human_type, human_scroll)
     - Session warmup (warmup_session)
  5. On DetectionError → save screenshot, log to Twenty CRM Activity, back off
  6. On success → save cookies, log Activity, return post URL
```

## Recommended Reading
- Patchright: https://github.com/Kaliiiiiiiiii-Vinyzu/patchright
- browser-use: https://github.com/browser-use/browser-use
- IG ban research: https://github.com/InstaPy/InstaPy/issues (read the "shadowban" threads)
- Residential proxy providers: IPRoyal, Bright Data, Smartproxy, Oxylabs
