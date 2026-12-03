# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in **bangbang-server** (e.g., authentication bypass, packet parsing panic/DoS, privilege escalation on `/admin/*`, or SQL injection):

1. **Do NOT open a public GitHub issue.**
2. Use GitHub **Private Vulnerability Reporting** (Security tab → Advisories → Report a vulnerability) or contact the repository maintainer directly.
3. Include clear reproduction steps, affected endpoints/packets, and potential impact.

## Production Hardening Reminders

- Never expose `/admin/buff`, `/api/admin/*`, or `/metrics` to the public internet; enforce both reverse-proxy / WAF blocks and loopback checks.
- Keep `BB_ENABLE_ADMIN_BUFF=false` in public deployments.
- Set `BB_SECURE_COOKIES=true` when serving over HTTPS.
- Restrict `BB_TRUSTED_PROXIES` strictly to your reverse proxy / tunnel / WireGuard gateway CIDRs.
