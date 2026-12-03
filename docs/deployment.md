# Production Deployment Guide

This guide covers deploying **BangBang Server** on Linux with **PostgreSQL 16+**, **systemd**, **Nginx**, **HAProxy**, and **logrotate**. Review [deploy/LAUNCH_CHECKLIST.md](../deploy/LAUNCH_CHECKLIST.md) before opening public traffic.

---

## Deployment Topologies

### 1. Direct VPS (Nginx + HAProxy + Go)

- **Nginx** ([deploy/nginx/bangbang.conf](../deploy/nginx/bangbang.conf)) terminates TLS 1.3 on `:443`, enforces per-IP rate/connection limits, blocks external `/admin/buff`, `/api/admin`, and `/metrics`, and proxies HTTP/CAPI to Go (`127.0.0.1:19083` — adjust `upstream bangbang_go` port in `bangbang.conf` to match `BB_HTTP_PORT`).
- **Go TCP & Policy** listen on `:49119` and `:41843` (or `:843` / `:41843` via HAProxy).

### 2. Homelab + Cloudflare Tunnel + VPS TCP Gateway

Flash `Socket` traffic cannot travel through HTTP-only tunnels, so public deployments behind NAT use two paths:

- **HTTP / CAPI:** Flash/Browser → Cloudflare (WAF blocking `/admin*`, `/api/admin*`, `/metrics`) → `cloudflared` → Homelab `127.0.0.1:19083`.
- **Static Assets:** Redirected (`302`) directly to Cloudflare R2 (`BB_ASSET_R2_URL`, `BB_ASSET_R2_REDIRECT=true`).
- **Sixcube TCP & Policy:** Flash → VPS public IP (`:843`, `:41843`, `:49119`) → HAProxy ([deploy/haproxy/bangbang-tcp.cfg](../deploy/haproxy/bangbang-tcp.cfg)) with `send-proxy-v2` → WireGuard tunnel (`10.66.66.2` → `10.66.66.1`) → Homelab Go server.

Required Homelab environment variables for this topology:

```dotenv
BB_TRUSTED_PROXIES=127.0.0.1/32,::1/128,10.66.66.2/32
BB_TCP_PROXY_PROTOCOL=true
BB_ADVERTISE_HOST=tcp.example.com
BB_PUBLIC_QUERY_URL=https://bangbang.example.com/capi
BB_SECURE_COOKIES=true
BB_ASSET_R2_URL=https://assets.ttuanthanh.tech
BB_ASSET_R2_REDIRECT=true
BB_ENABLE_ADMIN_BUFF=false
```

---

## Systemd & Logging (`/var/log/bangbang/server.log`)

1. Build the release binary:
   ```bash
   go build -o bangbang-server ./cmd/bangbang-server
   ```
2. Install the systemd unit from [deploy/bangbang.service](../deploy/bangbang.service) (adjust `User`, `Group`, `WorkingDirectory`, and `EnvironmentFile` to match your host).
   - `LogsDirectory=bangbang` (`0755`) ensures `/var/log/bangbang/` is created automatically by systemd.
   - `StandardOutput` and `StandardError` append to `/var/log/bangbang/server.log`.
   - `ExecStartPre` ensures `/var/log/bangbang/archive` exists.
3. Install the logrotate policy from [deploy/bangbang.logrotate](../deploy/bangbang.logrotate) into `/etc/logrotate.d/bangbang`:
   - **Schedule:** `daily`, keep **7** archives (`rotate 7`), or rotate early if file size reaches **100 MB** (`maxsize 100M`).
   - **Method:** `copytruncate`, `missingok`, `notifempty`, `compress` + `delaycompress`, `dateext` (`-%Y%m%d`).
   - **Archive directory:** `/var/log/bangbang/archive` (`createolddir 0755`).
   - Validate configuration with:
     ```bash
     sudo logrotate -d /etc/logrotate.d/bangbang
     ```

---

## PostgreSQL Backups

Use [deploy/backup/pg_backup_restore.sh](../deploy/backup/pg_backup_restore.sh) to run `pg_dump`, generate `.sha256` checksums, and verify restore against a scratch database (`bangbang_restore_verify`):

```bash
PG_DSN="postgres://user:pass@127.0.0.1:5432/bangbang?sslmode=disable" \
BACKUP_DIR="/var/backups/bangbang" \
./deploy/backup/pg_backup_restore.sh all
```

Old dumps beyond `RETENTION_DAYS` (default `14`) are pruned automatically.

---

## Health Checks & Observability

- `GET /health` — JSON status including DB connectivity, gamedata table count, and uptime.
- `GET /healthz` — Liveness probe (`200 {"ok":true,"status":"alive"}`).
- `GET /readyz` — Readiness probe (`200` when PostgreSQL responds to `Ping`, `503` otherwise).
- `GET /metrics` — Prometheus exposition metrics (restrict to `127.0.0.1` via Nginx/WAF).
