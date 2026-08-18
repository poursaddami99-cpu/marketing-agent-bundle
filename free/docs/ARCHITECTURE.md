# Free-Tier Architecture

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
             │                           │                           ▼
             │                           │                  Official OAuth
             │                           │                  ┌─────────────┐
             │                           │                  │ Bluesky     │
             │                           │                  │ Discord     │
             │                           │                  │ Mastodon    │
             │                           │                  │ Reddit      │
             │                           │                  │ Slack       │
             │                           │                  │ Tumblr      │
             │                           │                  │ YouTube*    │
             │                           │                  │ Threads*    │
             │                           │                  │ FB Pages*   │
             │                           │                  │ IG Bus.*    │
             │                           │                  └─────────────┘
             │
             │   local API calls
             ▼
   ┌─────────────────────────────┐
   │  Ollama :11434              │
   │  (local embeddings)         │
   └─────────────────────────────┘

   ┌──────────────────┐    ┌──────────────────┐
   │  Postgres :5432  │    │  Redis :6379     │
   │  (Postiz + n8n)  │    │  (Postiz queue)  │
   └──────────────────┘    └──────────────────┘

   ┌──────────────────────────────┐
   │  Caddy :80                   │
   │  (localhost reverse proxy)   │
   └──────────────────────────────┘
```
*Channels marked with asterisk require 1-7 day app review*

## What this kit does NOT include

- No mailcow (would need a domain)
- No listmonk (no email features in free tier)
- No Twenty CRM (no outreach in free tier)
- No browser-use (no IG/TikTok/FB personal)
- No Patchright (no browser automation)
- No residential proxies (not needed)
- No Postiz-agent CLI (Postiz REST API is enough for free tier)

## Resource Budget (M4 16GB)

| Service | RAM (idle) | RAM (peak) | Disk |
|---|---|---|---|
| Hermes + daemon | 300MB | 1GB | 500MB |
| n8n | 300MB | 600MB | 1GB |
| Postiz (NestJS + NextJS + Postgres + Redis + Temporal) | 1.2GB | 2.5GB | 3GB |
| Postgres | 100MB | 300MB | 500MB |
| Redis | 50MB | 100MB | 50MB |
| Ollama (when loaded) | 300MB | 4GB | 2GB |
| Caddy | 30MB | 50MB | 20MB |
| **Total (typical load)** | **~2.3GB** | **~9GB** | **~7GB** |

## Network Ports

All services are on localhost. No external ports required (no Cloudflare Tunnel needed for free tier — only useful if you want to access the dashboards from outside your home network, which we don't need unless you want to check on things from your phone).

| Port | Service |
|---|---|
| 80 | Caddy |
| 4200 | Postiz |
| 5678 | n8n |
| 11434 | Ollama |

## When to upgrade

When you find yourself saying:
- "I want to do cold email" → add domain + mailcow
- "I want to automate IG personal" → add proxies + browser-use
- "I want my own domain newsletter" → add domain + listmonk

The full kit (`marketing-agent-kit/`) has all of these. You can switch over by copying the full kit over this one and running `scripts/40-mailcow.sh` etc.
