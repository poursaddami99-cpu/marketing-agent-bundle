---
name: listmonk
description: Listmonk self-hosted newsletter + mailing list manager. API for campaigns, subscribers, lists.
---

# Listmonk — Newsletters + Bulk Email

## What it is
[knadh/listmonk](https://github.com/knadh/listmonk) (AGPL-3.0). Single binary, Postgres-backed, dashboard included.

## Access
- UI: http://localhost:9000 (user `marketing`, password in `.env LISTMONK_DB_PASSWORD`)
- API: http://localhost:9000/api
- Auth header: `Authorization: Basic <base64(user:pass)>` OR `X-Api-Key: <key>` (set in admin UI)

## Key endpoints
```
GET    /api/subscribers          list subscribers
POST   /api/subscribers          create
GET    /api/lists                list subscriber lists
POST   /api/lists                create list
GET    /api/campaigns            list campaigns
POST   /api/campaigns            create campaign (status=draft)
PUT    /api/campaigns/{id}/status  change status (running/paused/cancelled)
GET    /api/templates            list templates
POST   /api/templates            create template
GET    /api/analytics/campaigns/{id}  campaign analytics
```

## Campaign payload
```json
{
  "name": "August Newsletter",
  "subject": "What's new this month",
  "lists": [1, 2],
  "from_email": "hello@yourdomain.com",
  "type": "regular",
  "content_type": "html",
  "body": "<h1>Hello</h1>...",
  "send_at": "2026-08-15T14:00:00Z"
}
```

## SMTP
Listmonk needs an SMTP relay. We point it at mailcow (see `mailcow` skill). Configured in admin UI → Settings → SMTP:
- Host: `mailcow-mailcow-1` (Docker service name) — works on same network
- Port: `25`
- TLS: off (internal)

For production: use port 587 with STARTTLS and credentials.

## Hermes workflow
1. Draft campaign copy using `content-engine` skill.
2. Get user approval.
3. POST to `/api/campaigns` with `status="draft"`.
4. User reviews in listmonk UI.
5. PUT to `/api/campaigns/{id}/status` with `status="running"` (or schedule via send_at).

## Subscribers
- Import via CSV: POST /api/import with multipart file
- Capture forms: Postiz embed, n8n webhooks, Twenty CRM sync

## Pitfalls
- **Bounce handling**: enable webhook in Settings → Bounces. Mailcow sends DSNs to a special address; configure listmonk to parse them.
- **Unsubscribe headers** are mandatory for CAN-SPAM/GDPR compliance.
- **List segmentation** uses Postgres expressions. Hermes should let the user define segments in UI rather than code.
- **HTML rendering**: listmonk uses Go templates. Test emails before broadcasting.
