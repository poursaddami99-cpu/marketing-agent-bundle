# Channel Strategy

Per-platform guidance for the agent. Read this before drafting content for any channel.

---

## The Decision Matrix

| Platform | API? | Hermes path | Effort | Risk |
|---|---|---|---|---|
| X (Twitter) | ✅ OAuth (paid) | Postiz | Low | Low (if paid) |
| LinkedIn | ✅ OAuth | Postiz | Low | Low |
| Threads | ✅ OAuth | Postiz | Low | Low |
| Bluesky | ✅ App password | Postiz | Low | None |
| Mastodon | ✅ OAuth | Postiz | Low | None |
| Reddit | ✅ OAuth | Postiz | Low | Low |
| Discord | ✅ Bot token | Postiz | Low | None |
| Pinterest | ✅ OAuth | Postiz | Low | Low |
| Slack | ✅ Bot token | Postiz | Low | None |
| YouTube | ✅ Google API | Postiz (preferred) | Medium (app verification) | Low |
| YouTube | ⚠️ Browser fallback | Stealth | High | High |
| Instagram | ⚠️ IG Business API (free) | Postiz → IG Business | Medium (FB app review) | Low |
| Instagram | ❌ Browser only | Stealth | High | High |
| TikTok | ⚠️ TikTok API (free) | Postiz → TikTok | Medium (app review) | Medium |
| TikTok | ❌ Browser only | Stealth | High | Very high |
| Facebook Pages | ✅ Graph API | Postiz | Low | Low |
| Facebook Profile | ❌ Browser only | Stealth | High | Medium |

**Recommendation**: start with the green rows. Add yellow rows as you have time to do app reviews. Add red rows only with explicit burner accounts.

---

## Per-Platform Posting Cadence

| Platform | Frequency | Best times (US ET) | Format |
|---|---|---|---|
| X | 3-5x/day | 9am, 12pm, 3pm, 6pm, 9pm | Mix of tweets + threads |
| LinkedIn | 1-2x/day (weekdays) | 8am, 5pm | Long-form posts, no links |
| Threads | 2-3x/day | 12pm, 5pm, 9pm | Conversational, short |
| Bluesky | 1-3x/day | 10am, 2pm, 8pm | Similar to X |
| Mastodon | 1-3x/day | varies by instance | Similar to X |
| Reddit | 1-2x/week per subreddit | varies | Genuine value-add, no promo |
| Discord | varies | server-dependent | Match server culture |
| Pinterest | 5-15 pins/week | any | Visual, keyword-rich |
| Slack | varies | varies | Internal/community |
| YouTube | 1-2 videos/week | 2pm Thursday, 10am Saturday | Long-form video |
| Instagram | 1-2 posts/day, 3-10 stories | 11am, 7pm | Carousel > single image |
| TikTok | 1-3 videos/day | 7am, 12pm, 8pm | 15-60s videos, trending sounds |
| Facebook | 1 post/day | 1pm | Mix of content types |
| Email newsletter | 1/week (or 2x/month) | Tuesday 10am | Long-form, scannable |

---

## Content Atom Model

The same underlying "content atom" — a news item, a customer story, a product tip — should be:

- 1 long-form blog post (or just LinkedIn post)
- 1 X thread
- 2-3 single X tweets
- 1 Instagram carousel (5-10 slides)
- 1 Instagram reels / TikTok script
- 1 Threads post
- 1 Reddit-appropriate contribution
- 1 newsletter section
- 1 Pinterest pin (if visual)

Hermes drafts all of these from the same source atom, using the `content-engine` skill's per-platform formatting rules.

---

## Growth Tactics (organic)

For each platform, the highest-leverage growth tactics:

### X
- Reply to large accounts in your niche (within 15 min of their tweet)
- Threads > single tweets (more reach)
- Quote-tweet with insight, not "great point!"

### LinkedIn
- Engage with 5-10 posts before publishing your own (algos notice)
- First 60 minutes matter: respond to every comment
- Carousels (PDF) get 2-3x reach
- Polls drive comments = reach

### Instagram
- Reels > posts > carousels > single images (in reach order)
- Use 3-5 trending audios in Reels/month
- Carousel "save rate" is the strongest signal

### TikTok
- Watch time is the metric. Hook in first 1-2 seconds.
- Stitch/duet bigger creators
- Use trending sounds (TikTok Creative Center shows trends)

### YouTube
- Thumbnail + title = 80% of CTR
- First 30 seconds = 80% of retention
- End-screen + cards → longer sessions = more recommendations

### Reddit
- Provide value for months before any self-promotion
- Follow subreddit rules strictly (most ban direct promo)
- Use your real account, not a "brand" account (Redditors detect)

---

## Paid Promotion (optional)

If you want to run ads, the platforms have self-serve ad managers accessible via browser (no automation needed):

- **X Ads** — ads.twitter.com
- **LinkedIn Campaign Manager** — linkedin.com/campaignmanager
- **Meta Ads Manager** — business.facebook.com/adsmanager
- **TikTok Ads Manager** — ads.tiktok.com
- **Reddit Ads** — ads.reddit.com

Hermes can be told to **plan** ad campaigns (audience, copy, budget) but you should review before spending money.

---

## What the Agent Should Never Do

- **Auto-DM new followers** — instant spam signal on every platform
- **Auto-follow then unfollow** — banned since 2018 on IG, still flagged everywhere
- **Post the same content to 10 platforms simultaneously** — platforms share signal
- **Engage with porn/celebrity bot accounts** — poisons your graph signals
- **Buy followers/engagement** — fake accounts; detected and penalized
- **Mass comment "Great post! 🔥"** — engagement bait; actively penalized since 2019

---

## When to Pause and Ask the User

Trigger points where Hermes should pause for human input:

1. **Posting something potentially controversial** — even if "on brand"
2. **First post to a new platform** — get format approval
3. **After a detection event** — let user decide whether to push through
4. **Weekly review** — show metrics, ask "what should we adjust?"
5. **Monthly brand-voice check** — does the voice still match what you want?
6. **When accounts are getting aged** — proactively plan account rotation
