---
name: mailcow
description: mailcow-dockerized full mail server — SMTP, IMAP, webmail, Rspamd spam filtering.
---

# mailcow — Self-Hosted Mail Server

## What it is
[mailcow/mailcow-dockerized](https://github.com/mailcow/mailcow-dockerized) (GPL-3.0). Full email stack: Postfix + Dovecot + Rspamd + SOGo + ClamAV + Unbound + MySQL.

Heavy: ~1.5GB RAM idle, ~3GB under load. We deploy it as a separate docker-compose stack (data/mailcow-dockerized/).

## Setup order (must do BEFORE running the docker compose)
1. **Get a domain you control** (e.g. `yourdomain.com`)
2. **Point DNS** at your Mac mini's public IP:
   ```
   A     mail.yourdomain.com    → YOUR_PUBLIC_IP
   AAAA  mail.yourdomain.com    → YOUR_PUBLIC_IPv6 (if available)
   MX    @                      → 10 mail.yourdomain.com.
   TXT   @                      → "v=spf1 mx a -all"
   TXT   _dmarc                 → "v=DMARC1; p=quarantine; rua=mailto:dmarc-reports@yourdomain.com"
   ```
3. **Generate config** (scripts/40-mailcow.sh does this)
4. **Bring up**: `cd data/mailcow-dockerized && docker compose pull && docker compose up -d`
5. **First-time setup**: open `https://mail.yourdomain.com` (or via CF Tunnel)
   - Default login: `admin` / `moohoo`
   - Change password immediately
   - Add your domain: Configuration → Mail Setup → Domains → Add domain
   - Generate DKIM key for the domain → copy the DNS TXT record → add it → wait for propagation
6. **Verify**: 
   ```bash
   dig TXT default._domainkey.yourdomain.com +short
   dig MX yourdomain.com +short
   dig TXT _dmarc.yourdomain.com +short
   ```
7. **Add a mailbox** for yourself (Configuration → Mailboxes → Add mailbox)
8. **Set up email client** (use mail.yourdomain.com with IMAP/SMTP over STARTTLS)

## Sending cold outreach FROM mailcow
- Use a separate mailbox for outreach (e.g. `outreach@yourdomain.com`)
- Configure Rspamd to apply minimal spam filtering for this mailbox
- Keep volume under ~50 emails/day per mailbox for warmup period
- Always include unsubscribe link + physical address

## Deliverability checklist
- [ ] SPF record published
- [ ] DKIM signed and verified
- [ ] DMARC policy set (start with `p=none` to monitor, then `p=quarantine`)
- [ ] PTR (reverse DNS) set by your ISP/hosting provider — required for many receivers
- [ ] TLS certificate (mailcow handles this via Let's Encrypt automatically)
- [ ] Domain warmed up: send gradually increasing volume over 2-4 weeks
- [ ] List hygiene: bounce hard (>5%), unsubscribe complainers (>0.1%)

## Hermes workflow
1. Track outreach contacts in Twenty CRM
2. Listmonk sends bulk newsletters via mailcow SMTP
3. Cold email sequences: send via mailcow directly (SMTP API or webhook to mailcow's API)
4. Replies forwarded to a single inbox, parsed by Hermes into Twenty CRM activities

## Pitfalls
- **PTR record**: most home ISPs won't set reverse DNS for residential IPs. Email to Gmail/Yahoo will be heavily filtered or rejected. **Workaround**: use a VPS relay (e.g., a $5/mo Linode) for outbound, or accept deliverability hit.
- **macOS port 25**: many home ISPs block outbound port 25. Test with `telnet smtp.gmail.com 25` from your Mac mini. If blocked, you need a relay.
- **ClamAV** eats ~500MB RAM. Can be disabled if you don't receive attachments.
- **SOGo** webmail is a separate stack. Disable if you don't need it (saves RAM).
- **Update cadence**: mailcow updates often. Run `cd data/mailcow-dockerized && ./update.sh` monthly.
