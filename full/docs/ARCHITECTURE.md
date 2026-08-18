# Hermes Marketing Agent — Architecture

## System Diagram

```
                          ┌──────────────────────────────────────┐
                          │       Mac mini M4 (16GB)             │
                          │       macOS 15+                      │
                          └──────────────┬───────────────────────┘
                                         │
              ┌──────────────────────────┼──────────────────────────┐
              │                          │                          │
              ▼                          ▼                          ▼
    ┌─────────────────┐         ┌─────────────────┐         ┌─────────────────┐
    │  Hermes Agent   │◀───────▶│       n8n       │◀───────▶│   Postiz        │
    │  (the brain)    │  tools  │  (orchestrator) │  HTTP   │  (scheduler)    │
    │                 │  /MCP   │  :5678          │         │  :4200          │
    │  MiniMax M3     │         │                 │         │                 │
    └────────┬────────┘         └────────┬────────┘         └────────┬────────┘
             │                           │                           │
             │                           │ triggers                  │ OAuth
             │                           ▼                           ▼
             │                  ┌─────────────────┐         ┌─────────────────┐
             │                  │  Caddy proxy    │         │ X, LinkedIn,    │
             │                  │  :80/:443       │         │ Threads, Bluesky│
             │                  │                 │         │ Mastodon, etc.  │
             │                  └─────────────────┘         └─────────────────┘
             │
             │   direct API / tool calls
             │
   ┌─────────┼──────────┬──────────────┬─────────────┬──────────────────┐
   │         │          │              │             │                  │
   ▼         ▼          ▼              ▼             ▼                  ▼
┌──────┐ ┌──────┐  ┌────────┐  ┌──────────┐  ┌──────────┐      ┌────────────┐
│list- │ │Twenty│  │mailcow │  │ browser- │  │ Ollama   │      │Cloudflare  │
│monk  │ │ CRM  │  │ :25/143│  │   use    │  │ :11434   │      │ Tunnel     │
│:9000 │ │:3000 │  │  :443  │  │ Playwr.  │  │ (embed.) │      │ (optional) │
└──────┘ └──────┘  └────────┘  └──────────┘  └──────────┘      └────────────┘
   │         │          │              │
   │         │          │              ▼
   │         │          │     ┌──────────────────┐
   │         │          │     │  Patchright      │
   │         │          │     │  + fingerprint   │
   │         │          │     │  + proxy rotate  │
   │         │          │     └──────────────────┘
   │         │          │              │
   │         │          ▼              ▼
   │         │     ┌──────────────────────────┐
   │         │     │  IG, TikTok, FB, YT      │
   │         │     │  (browser-automated)     │
   │         │     └──────────────────────────┘
   │         │
   ▼         ▼
 Postgres  Postgres
 (shared)  (separate)
```

## Data Flow: A Typical Posting Run

```
1. User → Hermes: "Post this week's content calendar to all channels"
2. Hermes → content-engine skill → drafts 7 posts, tailored per platform
3. Hermes → user: "Here's the calendar. Approve? [y/n]"
4. Hermes → n8n: POST /webhook/schedule-week
5. n8n → splits into platform-specific branches
6a. Safe channels (X/LinkedIn/Threads/etc) → Postiz API → OAuth post
6b. Risky channels (IG/TikTok/FB/YT) → browser-use with Patchright + fingerprint
     → human-like timing → residential proxy → post
7. n8n → stores result in Twenty CRM as "Activity"
8. n8n → returns status to Hermes
9. Hermes → user: "Posted 9/10 successfully. TikTok flagged for review."
```

## Data Flow: Cold Outreach

```
1. User → Hermes: "Find 50 leads in [ICP] and start a 3-email sequence"
2. Hermes → content-engine → draft sequence (with unsubscribe + CAN-SPAM footer)
3. Hermes → user: "Approve copy? [y/n]"
4. Hermes → Twenty CRM → create Lead records
5. Hermes → mailcow (via SMTP relay) → queue day 1 email
6. Hermes → listmonk → create drip campaign
7. listmonk → mailcow SMTP → send
8. Mailcow → tracks bounces/replies via Rspamd
9. Replies → forwarded to Twenty CRM + Hermes inbox
10. Hermes → user: "12 replies received. 3 positive. Drafting follow-ups."
```

## Resource Budget (M4 16GB)

| Service | RAM (idle) | RAM (peak) | Disk |
|---|---|---|---|
| Hermes + daemon | 300MB | 1GB | 500MB |
| n8n | 300MB | 600MB | 1GB |
| Postiz (NestJS + NextJS + Postgres + Redis + Temporal) | 1.2GB | 2.5GB | 3GB |
| Listmonk | 100MB | 200MB | 200MB |
| Twenty CRM | 400MB | 800MB | 1GB |
| Mailcow (Postfix+Dovecot+Rspamd+SOGo+ClamAV) | 1.5GB | 2.5GB | 4GB |
| browser-use (per task) | 500MB | 1.5GB | 200MB |
| Ollama (when loaded) | 300MB | 4GB | 2GB |
| **Total (typical load)** | **~4GB** | **~10GB** | **~12GB** |

ClamAV can be disabled to save 500MB. Ollama is optional.

## Network Ports

| Port | Service | Public? |
|---|---|---|
| 22 | SSH | via Cloudflare Tunnel only |
| 25 | SMTP (mailcow) | open outbound, closed inbound |
| 80/443 | Caddy reverse proxy | optional via CF Tunnel |
| 143/993 | IMAP (mailcow) | via CF Tunnel only |
| 3000 | Twenty | localhost or CF |
| 4200 | Postiz | localhost or CF |
| 5678 | n8n | localhost or CF |
| 9000 | Listmonk | localhost or CF |

**Recommendation:** Keep everything localhost. Expose only what you need through Cloudflare Tunnel (free, no port forwarding required).
