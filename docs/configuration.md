# Configuration Reference

Configuration is loaded in `internal/config/config.go` with strict precedence:

**CLI flags > Environment variables (`BB_*`) > Built-in defaults**

All optional URL settings (`BB_ASSET_R2_URL`, `BB_ASSET_FALLBACK_URL`, `BB_PUBLIC_QUERY_URL`) treat `""`, `off`, `none`, or `disabled` (case-insensitive) as disabled.

---

## Network & Listener Settings

| Env Variable | CLI Flag | Default | Description |
|---|---|---|---|
| `BB_BIND` | `--bind` | `127.0.0.1` | HTTP bind host |
| `BB_HTTP_PORT` | `--port` | `19083` | HTTP listen port |
| `BB_TCP_BIND` | `--tcp-bind` | `0.0.0.0` | Sixcube TCP & Flash Policy bind host |
| `BB_TCP_PORT` | `--tcp-port` | `49119` | Sixcube TCP listen port (`0` disables) |
| `BB_POLICY_PORT` | `--policy-port` | `41843` | Flash Socket Policy listen port (`0` disables) |
| `BB_ADVERTISE_HOST` | `--advertise-host` | `127.0.0.1` | Host advertised in `/rez/server.cub`, `/rez/serverList.cub`, and `S906` (auto-detects LAN IP if `127.0.0.1`/`0.0.0.0` and `BB_TCP_BIND=0.0.0.0`) |
| `BB_PUBLIC_QUERY_URL` | `--public-query-url` | `""` | Public CAPI base URL advertised in `S1016` (e.g. `https://bangbang.example.com/capi`) |

---

## Database & Lifecycle

| Env Variable | CLI Flag | Default | Description |
|---|---|---|---|
| `BB_DATABASE_URL` | `--database-url` | `""` | PostgreSQL 16+ connection DSN (e.g. `postgres://postgres:postgres@127.0.0.1:5432/bangbang?sslmode=disable`) |
| `BB_DB_MAX_CONNS` | `--db-max-conns` | `80` | Maximum `pgxpool` connections (must be `> 0`) |
| *(flag only)* | `--db-max-conn-lifetime` | `30m` | Maximum pooled connection lifetime |
| *(flag only)* | `--db-max-conn-idle-time` | `5m` | Maximum idle pooled connection duration |
| `BB_DATA_DIR` | `--data-dir` | `./data` | Directory containing `xmlpack/` and `gamedata/` |
| `BB_WWW_DIR` | `--www-dir` | `./www` | Directory containing web login shell and `admin/buff/` |
| `BB_SKIP_GAMEDATA` | `--skip-gamedata` | `false` | Skip loading XML/JSON gamedata on startup |
| `BB_LOG_LEVEL` | `--log-level` | `debug` | Log level: `debug`, `info`, `warn`, `error` |
| `BB_LAUNCH_ID` | `--launch-id` | `""` | Optional instance identifier exposed on `/health` |
| `BB_SHUTDOWN_TIMEOUT` | `--shutdown-timeout` | `10s` | Graceful shutdown timeout |
| `BB_PPROF_ADDR` | `--pprof-addr` | `""` | Loopback-only `pprof` listen address (e.g. `127.0.0.1:6060`) |

---

## Client Assets & Cloudflare R2

| Env Variable | CLI Flag | Default | Description |
|---|---|---|---|
| `BB_ASSET_R2_URL` | `--asset-r2-url` | `https://assets.ttuanthanh.tech` | Base URL of public R2 bucket for Flash client assets (`off` disables) |
| `BB_ASSET_PREFER_R2` | `--asset-prefer-r2` | `true` | Prefer R2 before checking local `BB_WWW_DIR` |
| `BB_ASSET_R2_REDIRECT` | `--asset-r2-redirect` | `true` | Return `302 Found` to R2 for non-loopback hosts (loopback hosts proxy transparently) |
| `BB_ASSET_FALLBACK_URL` | `--asset-fallback-url` | `""` | Optional upstream fallback mirror when missing locally and in R2 |
| `BB_ASSET_CACHE_FALLBACK` | `--asset-cache-fallback` | `true` | Cache fallback-fetched assets into `BB_WWW_DIR` |

> **Disabling or replacing default R2:**
> - Point to your own bucket: `BB_ASSET_R2_URL=https://assets.example.com`
> - Serve strictly from local `www/`: `BB_ASSET_R2_URL=off`

---

## Security, Proxy & Rate Limiting

| Env Variable | CLI Flag | Default | Description |
|---|---|---|---|
| `BB_SECURE_COOKIES` | `--secure-cookies` | `false` | Set `Secure` attribute on auth session cookies (enable behind HTTPS) |
| `BB_TRUSTED_PROXIES` | `--trusted-proxies` | `""` | Comma-separated trusted proxy CIDRs/IPs (e.g. `127.0.0.1/32,10.66.66.2/32`) |
| `BB_TCP_PROXY_PROTOCOL` | `--tcp-proxy-protocol` | `false` | Accept HAProxy PROXY protocol v1/v2 headers on TCP/Policy from `BB_TRUSTED_PROXIES` |
| `BB_TCP_MAX_CONNS_PER_IP` | `--tcp-max-conns-per-ip` | `30` | Max concurrent TCP connections per client IP (`<= 0` disables) |
| `BB_TCP_CONNECT_RATE_PER_MIN` | `--tcp-connect-rate-per-min` | `60` | Max new TCP connections per minute per IP (`<= 0` disables) |
| `BB_AUTH_HASH_CONCURRENCY` | `--auth-hash-concurrency` | `0` | Max concurrent Argon2id hashes (`0` uses `runtime.NumCPU()`) |
| `BB_ENABLE_ADMIN_BUFF` | `--enable-admin-buff` | `false` | Enable loopback-only `/admin/buff/` & `/api/admin/*` endpoints |
| `BB_ADMIN_KEY_FILE` | `--admin-key-file` | `""` | Custom admin key file path outside `www/` (defaults to `<BB_DATA_DIR>/admin_buff.key`; requires `BB_ENABLE_ADMIN_BUFF=true`) |
