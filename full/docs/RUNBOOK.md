# Day-2 Operations Runbook

For after the initial setup is complete. Daily, weekly, monthly tasks.

---

## Daily (5 minutes)

```bash
# 1. Verify all services still healthy
cd ~/marketing-agent-kit
./scripts/99-healthcheck.sh

# 2. Check for failed posts (Postiz UI or API)
curl -s http://localhost:4200/api/public/v1/posts?status=failed \
  -H "Authorization: Bearer $POSTIZ_API_KEY" | jq

# 3. Check mailcow queue (pending emails)
# Login to mailcow UI → Queue → Status
# Anything stuck > 1h = investigate
```

**Hermes can do this for you** — just say "do the daily checkup."

---

## Weekly (30 minutes)

```bash
# 1. Review engagement metrics (Postiz analytics)
# 2. Review outreach reply rate (Twenty CRM)
# 3. Check for new OAuth app expirations
# 4. Check disk usage
df -h ~

# 5. Check for docker image updates
cd ~/marketing-agent-kit
docker compose pull --dry-run  # see what would update
```

**Then**:
- Update content calendar for next week
- Adjust posting times based on engagement data
- Review and prune low-performing hashtags
- Reply to any unanswered DMs / comments

---

## Monthly (1 hour)

```bash
# 1. Pull updated docker images
cd ~/marketing-agent-kit
docker compose pull
docker compose up -d

# 2. Update mailcow
cd data/mailcow-dockerized
./update.sh

# 3. Backup critical volumes
docker run --rm \
  -v marketing-kit_pg_data:/from \
  -v ~/backups:/to \
  alpine tar czf /to/postgres-$(date +%Y%m%d).tar.gz -C /from .

docker run --rm \
  -v marketing-kit_mailcow_vol:/from \
  -v ~/backups:/to \
  alpine tar czf /to/mailcow-$(date +%Y%m%d).tar.gz -C /from .

# 4. Rotate API keys (production hygiene)
# Generate new keys in each service, update .env

# 5. Review and prune listmonk subscribers
# Login → Subscribers → filter by last_open > 90d → unsubscribe or re-engage campaign

# 6. Review Twenty CRM
# Look at stale opportunities, close out dead leads
```

---

## Quarterly

- **Brand voice refresh**: re-read `config/brand_voice.md`, update for any new positioning
- **Channel audit**: which platforms are working? Cut the ones that aren't
- **Account rotation**: if any account is aging out, plan a transition to a new one
- **Security audit**: review who has API access, rotate all tokens

---

## Disaster Recovery

### If a service is down

```bash
# Check status
docker ps -a --filter name=marketing-

# Restart a specific service
docker compose restart postiz

# View logs
docker logs marketing-postiz --tail 100 -f

# Nuclear option: rebuild
docker compose down
docker compose up -d
```

### If a Postgres volume is corrupted

```bash
# Stop dependent services
docker compose stop postiz listmonk twenty

# Restore from backup
docker run --rm \
  -v marketing-kit_pg_data:/from \
  -v ~/backups:/to \
  alpine ash -c "cd /from && tar xzf /to/postgres-YYYYMMDD.tar.gz --strip 1"

# Restart
docker compose up -d
```

### If accounts are banned

See `docs/ANTIBAN.md` → "Permanent ban" → start fresh account, wait 30 days.

### If mailcow is blacklisted

1. Check your IP reputation: https://mxtoolbox.com/blacklists.aspx
2. If listed: contact the blocklist's delisting form (most have one)
3. Switch to a relay (e.g., a $5/mo VPS running postfix as a relay)
4. Reduce volume until reputation recovers

---

## Performance Tuning

### Postiz slow to start?
- Postgres is the bottleneck. Add `--shm-size=1g` to the postgres service in docker-compose.yml
- Reduce Temporal workflow history retention

### Listmonk subscribers table slow?
- Add an index on `(status, created_at)` if you have 100k+ subscribers
- Run VACUUM ANALYZE monthly

### Mailcow eating all the RAM?
- Disable ClamAV (set `SKIP_CLAMD=y` in mailcow.conf)
- Disable SOGo webmail if you don't need it
- Reduce Rspamd history retention

### Mac mini thermal throttling?
```bash
# Check CPU temp
sudo powermetrics --samplers smc -i 1000 -n 1 | grep -i "CPU die temperature"

# Fan control (requires Macs Fan Control app)
# Set fans to >4000 RPM if temp > 80°C
```

---

## Cost Optimization

### Free tier limits to watch

- **PostgreSQL connections**: each service opens ~10-25. Total <100 is fine on a single instance.
- **Docker logs**: rotate or set `json-file` driver with max-size.
- **Mailcow disk**: keep an eye on `/var/lib/docker/volumes/mailcow_vol` — backups + spam folder grow.

### Things you DON'T need to pay for

- ❌ Buffer / Hootsuite / Later — Postiz does this
- ❌ Mailchimp / ConvertKit — listmonk does this
- ❌ HubSpot CRM free tier — Twenty does this
- ❌ Zapier / Make for simple flows — n8n does this
- ❌ Email warmup services — your warmup protocol in `platform_warmup.py` does this

### Things worth paying for

- ✅ A real domain name ($12/yr) — required for mailcow + brand
- ✅ Residential proxies ($15-30/mo) — if automating IG/TikTok/FB
- ✅ Cloudflare Pro ($20/mo) — only if you want advanced WAF rules
- ✅ BetterMac (AppleCare+) — if you care about uptime guarantees

---

## When to Reach Out

If something breaks that you can't fix in 30 minutes:

1. Capture logs: `./scripts/99-healthcheck.sh > logs-$(date +%Y%m%d).txt`
2. Note what you were doing when it broke
3. Bring the logs to Hermes ("here's what happened, help me debug")
4. Or post in the relevant project's GitHub Discussions:
   - Postiz: https://github.com/gitroomhq/postiz-app/discussions
   - listmonk: https://github.com/knadh/listmonk/discussions
   - mailcow: https://community.mailcow.email/
   - Twenty: https://github.com/twentyhq/twenty/discussions

Hermes can help draft the question with the right context.

---

## Appendix: Useful One-Liners

```bash
# All marketing containers
docker ps --filter name=marketing- --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Total memory used by stack
docker stats --no-stream --format "table {{.Name}}\t{{.MemUsage}}" $(docker ps --filter name=marketing- -q) | awk 'NR>1 {sum += $2} END {print sum " total"}'

# List all env vars (sanity check that .env is loaded)
docker compose config | grep -E "(POSTGRES|LISTMONK|TWENTY|POSTIZ)_" | sort

# Restart everything (rare, but useful)
cd ~/marketing-agent-kit && docker compose restart

# Tail all logs from all services
docker compose logs -f --tail 100

# Reset everything (DANGER: deletes all data)
cd ~/marketing-agent-kit
docker compose down -v
rm -rf data/*
./scripts/10-bootstrap.sh
```
