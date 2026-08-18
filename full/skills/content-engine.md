---
name: content-engine
description: Drafting social posts and emails — brand-voice aware, per-platform formatting, RAG over past content.
---

# Content Engine

The brand-voice-driven drafting layer. Reads `config/brand_voice.md` for tone, uses Ollama embeddings for content similarity / deduplication.

## Inputs Hermes should always collect before drafting
1. **Goal** — awareness / engagement / lead / conversion?
2. **Audience segment** — who is this for?
3. **CTA** — what action should they take?
4. **Reference** — link, paste, or topic description
5. **Platforms** — which channels to draft for?
6. **Approval mode** — full draft for approval, or post-once-approved?

## Brand voice
Read `config/brand_voice.md`. If empty, prompt the user to fill it in (or accept defaults).

The Ollama embeddings (`nomic-embed-text`) are used to:
- Score draft similarity to past content (avoid repetition)
- Pull the top 3 most semantically related past posts for context

## Per-platform formatting

### X (Twitter)
- 280 chars hard limit
- Single tweet OR thread (1/N prefix if thread)
- 1-2 hashtags max, at end
- Hook in first 5 words

### LinkedIn
- 150-300 words sweet spot
- Line breaks between paragraphs (single sentence paragraphs)
- First line is the hook — no "I" start
- 3-5 hashtags at end
- No links in body (kills reach) — put in first comment if needed

### Threads
- 500 chars max
- Conversational, less polished than LinkedIn
- Casual hashtags (1-3)

### Bluesky
- 300 chars
- Plain text, no special formatting

### Mastodon
- 500 chars (instance-dependent)
- CW (content warning) for sensitive topics
- Hashtag strategy similar to X

### Discord
- 2000 chars
- Markdown supported
- Use threads for long content

### Reddit
- Title + body
- Follow subreddit rules strictly
- No overt self-promotion

### Pinterest
- Pin title + description
- Image is mandatory
- Keywords for search

### Instagram
- Caption: 125-150 chars before "more" cut
- Up to 30 hashtags (vary them)
- Alt text for accessibility
- CTA in caption or first comment

### TikTok
- Caption: 150 chars max
- Trending sounds / hashtags
- Hook in first 1-2 seconds of video (script, not caption)

### YouTube
- Title: 60-70 chars, keyword-rich
- Description: first 2 lines matter most (visible above "show more")
- Tags: 5-8 relevant
- Thumbnail: separate asset

### Email newsletter
- Subject: 30-50 chars, curiosity + value
- Preview text: 40-100 chars
- Body: scannable, one main idea, single CTA
- Signature: name + role + unsubscribe

## Workflow

```python
# Pseudocode for Hermes
def draft_content(brief, brand_voice, platforms):
    # 1. Load brand voice
    voice = read_file("config/brand_voice.md")

    # 2. RAG: find similar past posts
    past_posts = ollama_search(brief.summary, top_k=3)

    # 3. Per-platform drafts
    drafts = {}
    for platform in platforms:
        prompt = build_prompt(
            brief=brief,
            voice=voice,
            platform=platform,
            examples=past_posts[platform],
            constraints=PLATFORM_RULES[platform],
        )
        drafts[platform] = llm_call(prompt, model="MiniMax-M3")

    # 4. Score each draft (similarity to past → flag duplicates)
    for platform, draft in drafts.items():
        score = ollama_similarity(draft, past_posts[platform])
        if score > 0.92:
            draft.metadata["warning"] = "Very similar to past content"

    return drafts
```

## Approval flow

**Always** present drafts to the user before scheduling. The pattern:

```
Hermes: "I've drafted 5 versions, one per platform. Want to review them?"
        [shows drafts]
User: "Looks good. Schedule them."
Hermes: "When? And to which accounts?"
User: "Tomorrow at 9am, all of them."
Hermes: "Scheduled. Here's the calendar: [link]"
```

If the user wants autonomous posting (no per-post approval), they can set `AUTO_POST=true` in `.env` — but default is approval-required.

## Output templates
Hermes should produce content as structured data so the scheduling system can parse it:

```json
{
  "post": {
    "platform": "linkedin",
    "account": "main",
    "text": "...",
    "media": [{"url": "...", "alt_text": "..."}],
    "hashtags": ["...", "..."],
    "scheduled_at": "2026-08-15T14:00:00Z"
  }
}
```

## Pitfalls
- **Don't paste the same text across platforms** — each has its own format/voice norms. Always rewrite per-platform.
- **Hashtag stuffing** is penalized by every platform. Use 3-5 on X/LinkedIn, 10-20 on Instagram (varied each time).
- **Links in posts** kill reach on most platforms (X, LinkedIn, IG). Put in comments or bio.
- **Engagement bait** ("like if you agree", "tag a friend") is now actively demoted by IG and LinkedIn.
- **Image alt text** matters for accessibility AND for some search signals.
