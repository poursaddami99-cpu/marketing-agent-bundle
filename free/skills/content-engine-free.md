---
name: content-engine-free
description: Drafting social posts for free-tier channels. Brand-voice aware, per-platform formatting.
---

# Content Engine (Free Tier)

The drafting layer. Reads `config/brand_voice.md` for tone. Uses Ollama embeddings for content similarity / deduplication.

## Inputs Hermes always collects

1. **Goal** — awareness / engagement / leads?
2. **Audience segment** — who is this for?
3. **CTA** — what action should they take?
4. **Reference** — link, paste, or topic description
5. **Channels** — which of the connected platforms?
6. **Approval mode** — default is "show me first"

## Per-platform formatting (free tier only)

### Bluesky
- 300 chars
- Plain text, no fancy formatting
- Hashtags work but don't go overboard (3-5 max)
- Threads via "reply to self" pattern
- Casual, conversational

### Discord
- 2000 chars per message
- Markdown supported (**bold**, *italic*, `code`)
- Use threads for long content
- Match server culture

### Mastodon
- 500 chars (instance-dependent, some allow more)
- Use CW (content warning) for sensitive topics
- Hashtags as discovery (3-5)
- Federated audience — wide reach

### Reddit
- Title + body
- Follow subreddit rules strictly (most ban direct promo)
- No overt self-promotion (Redditors detect)
- Use your real account, not a brand persona

### Slack
- 2000 chars per message
- Slack markdown (different from standard)
- Blocks/attachments for rich content
- Most useful for internal/community channels

### Tumblr
- 1000 chars caption + images
- Reblogs drive reach (unlike other platforms)
- Tags are the discovery mechanism (10-20)
- Long-form reblogs work well

### YouTube (after approval)
- Title: 60-70 chars, keyword-rich
- Description: first 2 lines matter most
- Tags: 5-8 relevant
- Thumbnail = 80% of CTR

### Threads (after approval)
- 500 chars max
- Conversational
- 1-3 hashtags

### Facebook Pages (after approval)
- 80,000 chars but engagement drops fast
- First 3 lines matter (preview cut)
- 2-5 hashtags

### Instagram Business (after approval)
- Caption: 125-150 chars before "more" cut
- Up to 30 hashtags (vary them!)
- Alt text for accessibility
- Reels > posts > carousels > single images (in reach order)

### Pinterest (after approval)
- Pin title + description (500 chars)
- Image is mandatory (1000x1500px ideal)
- Keywords in description for search
- Boards matter (curate them)

## Approval flow (always)

```
Hermes: "Drafted 5 platform-specific versions. Want to review?"
        [shows drafts]
User:   "Looks good. Schedule them for tomorrow 9am across all channels."
Hermes: "Scheduled. Here's the calendar: [link]"
```

If the user wants autonomous posting, they can set `AUTO_POST=true` in `.env` — but default is approval.

## Pitfalls

- **Don't paste the same text across platforms** — each has its own format/voice norms. Rewrite per platform.
- **Engagement bait** ("like if you agree!") is penalized everywhere.
- **Cross-posting** is fine if the content is genuinely appropriate for each platform (e.g., a product update), but **format-different** each time.
- **Links kill reach** on Bluesky, Reddit, Mastodon. Put links in replies, bio, or first comment.
- **Hashtag stuffing** (30 identical tags) is spam. Vary them.

## Output schema

```json
{
  "post": {
    "platform": "bluesky",
    "account": "main",
    "text": "...",
    "media": [{"url": "...", "alt_text": "..."}],
    "hashtags": ["...", "..."],
    "scheduled_at": "2026-08-15T14:00:00Z"
  }
}
```

## Recommended posting cadence

| Platform | Posts/day | Best times (US ET) |
|---|---|---|
| Bluesky | 3-5 | 9am, 12pm, 3pm, 6pm, 9pm |
| Discord | varies | server-dependent |
| Mastodon | 1-3 | 10am, 2pm, 8pm |
| Reddit | 1-2/week per sub | varies |
| Slack | varies | channel-dependent |
| Tumblr | 1-3 | varies |
| YouTube | 1-2/week | 2pm Thursday |
| Threads | 2-3 | 12pm, 5pm, 9pm |
| Facebook | 1 | 1pm |
| Instagram | 1-2 + stories | 11am, 7pm |
| Pinterest | 5-15 pins/week | any |
