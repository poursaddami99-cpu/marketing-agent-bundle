# Day-2 Operations — Free Tier

For after the initial setup is complete.

---

## Daily (5 min)

```bash
# Verify services still up
cd ~/marketing-agent-kit-free
bash scripts/99-healthcheck.sh

# Review scheduled posts in Postiz UI
open http://localhost:4200

# Check for failed posts
curl -s http://localhost:4200/api/public/v1/posts?status=failed \
  -H "Authorization: Bearer $POSTIZ_API_KEY" | jq
```

Hermes can do all of this for you — just say "do the daily checkup."

---

## Weekly (30 min)

```bash
# 1. Review engagement metrics per platform (Postiz UI)
# 2. Draft next week's content calendar
# 3. Check for OAuth app expirations (rare)
# 4. Check disk usage
df -h ~
```

Then:
- Update content calendar
- Adjust posting times based on engagement data
- Reply to unanswered DMs/comments
- Engage with 10-15 accounts in your niche (genuine engagement)

---

## Monthly (1 hour)

```bash
# 1. Pull updated docker images
cd ~/marketing-agent-kit-free
docker compose pull
docker compose up -d

# 2. Backup the database
docker exec -i free-pg pg_dump -U marketing marketing | gzip > ~/backups/postgres-$(date +%Y%m%d).sql.gz

# 3. Review OAuth tokens (rotate any that are old)
```

---

## What if a service is down

```bash
# Check what's happening
docker ps -a --filter name=free-

# Restart one service
docker compose restart postiz

# View logs
docker logs free-postiz --tail 100 -f

# Nuclear: rebuild
docker compose down
docker compose up -d
```

---

## Performance Tuning

### Postiz slow to start?
- Postgres is the bottleneck. Add `--shm-size=1g` to the postgres service.
- Reduce Temporal workflow history retention.

### Ollama eating too much RAM?
- It's only loaded when you actually call it. Check that n8n isn't constantly pinging.
- Use a smaller model: `docker exec free-ollama ollama pull all-minilm` (only 46MB).

### Mac mini getting warm?
```bash
# Check CPU temp
sudo powermetrics --samplers smc -i 1000 -n 1 | grep -i "CPU die temperature"
```

---

## Cost Optimization

### Things you DON'T need to pay for (already $0)
- ❌ Buffer / Hootsuite / Later → Postiz
- ❌ Mailchimp / ConvertKit → skip in free tier
- ❌ HubSpot CRM free tier → skip in free tier
- ❌ Zapier / Make → n8n
- ❌ Email warmup services → no outreach in free tier

### When to add costs
- A domain ($12/yr) — when you want to upgrade to full kit
- Residential proxies ($15-30/mo) — when you want to automate IG/TikTok
- Cloudflare Pro ($20/mo) — only if you want remote dashboard access with advanced WAF

---

## Useful One-Liners

```bash
# All marketing containers
docker ps --filter name=free- --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Total memory used by stack
docker stats --no-stream --format "table {{.Name}}\t{{.MemUsage}}" $(docker ps --filter name=free- -q)

# Restart everything
cd ~/marketing-agent-kit-free && docker compose restart

# Tail all logs
docker compose logs -f --tail 100

# Reset everything (DANGER: deletes all data)
cd ~/marketing-agent-kit-free
docker compose down -v
rm -rf data/*
bash scripts/10-bootstrap.sh
```
