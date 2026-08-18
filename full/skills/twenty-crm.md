---
name: twenty-crm
description: Twenty CRM — self-hosted, GraphQL + REST API. Track contacts, companies, opportunities.
---

# Twenty CRM — Self-Hosted CRM

## What it is
[twentyhq/twenty](https://github.com/twentyhq/twenty) (AGPL-3.0). Modern Notion-style CRM. GraphQL + REST API.

## Access
- UI: http://localhost:3000
- API: http://localhost:3000/rest/* (or /graphql)
- Token: `TWENTY_API_TOKEN` in `.env` (created in UI → Settings → Developers)

## Core entities
- **People** (contacts) — name, email, phone, job title, city
- **Companies** — name, domain, industry, employees
- **Opportunities** — name, amount, stage, close date, pointOfContact
- **Activities** — log of emails, calls, meetings, social posts
- **Notes** — free text attached to anything

## Useful REST endpoints (with token)
```
GET    /rest/people                  list contacts
POST   /rest/people                  create contact
PATCH  /rest/people/{id}             update
GET    /rest/companies               list companies
POST   /rest/opportunities           create deal
GET    /rest/opportunities?filter=... filtered list
POST   /rest/activities              log activity
```

## Common filters
```bash
# People with email containing "acme.com"
curl -H "Authorization: Bearer $TWENTY_API_TOKEN" \
  "http://localhost:3000/rest/people?filter=emails.primaryEmail[like]:%acme.com"

# Open opportunities over $10k
curl -H "Authorization: Bearer $TWENTY_API_TOKEN" \
  "http://localhost:3000/rest/opportunities?filter=amount[gt]:10000,stage[neq]:Closed%20Won"
```

## Hermes workflow
1. Inbox triage: when replies come in, Hermes creates/updates People records and logs Activities
2. Outreach: pull leads from a list, create Opportunities, start a sequence
3. Analytics: query Opportunities weekly for pipeline reports
4. Cross-link: every social post / email sent → log as Activity against the relevant Person/Company

## MCP server
[mhenry3164/twenty-crm-mcp-server](https://github.com/mhenry3164/twenty-crm-mcp-server) (MIT) wraps Twenty in MCP tools — if Hermes is using MCP, install this for natural-language CRM access.

## Pitfalls
- **Workspace setup**: Twenty requires creating a workspace on first login. Default workspace name = your user name. Use Settings → Workspace name to rename.
- **Custom fields**: create custom fields for your domain (e.g., "Lead Source", "Industry Vertical") via Settings → Data Model.
- **API tokens** are per-user. Use one per agent (not per request).
- **Rate limits**: default 1000 req/min. Enough for most use cases.
- **Backups**: Postgres volume `pg_twenty` is not replicated. Add a cron job to dump it nightly.
