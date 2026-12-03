# BangBang Server

A **Go** game server implementation for the classic **Flash BangBang** tank shooter, built around **Sixcube Binary TCP**, **Flash Socket Policy**, **HTTP CAPI**, **PostgreSQL 16+**, and **Cloudflare R2** static asset delivery.

[Documentation](#documentation) | [Quick Start](#quick-start) | [Tiếng Việt](#tiếng-việt) | [License](#license)

---

> **Legal Disclaimer**
>
> This repository contains **server-side source code, gamedata XML/JSON definitions, deployment configurations, and minimal web shells only**. It does **not** include copyrighted third-party Flash SWF/DAT game client binaries or media assets. This project is provided strictly for educational, research, and interoperability purposes and is not affiliated with or endorsed by the original game publisher or trademark owners.

---

## Key Capabilities

- **Flash-First Native Transport:** Sixcube binary TCP (`:49119`), Flash Socket Policy (`:41843`), and HTTP CAPI / web shell (`:19083`) with dynamic `server.cub` and `serverList.cub`.
- **In-Memory Combat Arenas:** 91 playable tank kits, PvP modes, PvE chapters, World Boss rounds, Bot AI profiles, deterministic combat math, and 120s reconnect grace, committing match outcomes atomically to PostgreSQL.
- **Persistent Progression & Economy:** Embedded `goose` PostgreSQL migrations, Argon2id password hashing, immutable economy ledger, shops, boosters, crystals, skins, guilds, mail, friends, and rankings.
- **R2 Client Asset Delivery:** Pre-configured to serve static Flash client assets from `https://assets.ttuanthanh.tech` (loopback transparent proxy or public `302` redirect), easily overridden or disabled via `BB_ASSET_R2_URL`.
- **Production Hardening:** Per-IP HTTP & TCP rate limits, PROXY protocol v1/v2 + `BB_TRUSTED_PROXIES` support, bounded Argon2id concurrency, loopback-only `/admin/buff/`, `/healthz`, `/readyz`, and `/metrics`.

---

## Quick Start

### Prerequisites

- **Go** (version declared in [go.mod](go.mod))
- **PostgreSQL 16+** (or **Docker** with `docker compose`)
- A Flash-compatible client / launcher pointing to `http://127.0.0.1:19083/`

### 1. Start PostgreSQL

```bash
docker compose up -d postgres
```

### 2. Configure & Run

```bash
cp .env.example .env
./run.sh
```

Or using [Makefile](Makefile):

```bash
make db-up
make run
```

On startup, the server applies embedded SQL migrations, loads XML/JSON gamedata from `./data`, and opens `:19083` (HTTP), `:49119` (Sixcube TCP), and `:41843` (Flash Policy).

### 3. Build & Test

```bash
go vet ./...
go build -o bangbang-server ./cmd/bangbang-server
go test -race ./...
```

*(Database-backed tests use `testcontainers-go` automatically when Docker is available, or `BB_TEST_DATABASE_URL`.)*

---

## Documentation

| Document | Description |
|---|---|
| [docs/architecture.md](docs/architecture.md) | System topology, transport layers, package layout, and runtime design |
| [docs/configuration.md](docs/configuration.md) | Full reference for CLI flags, `BB_*` environment variables, and R2 asset defaults |
| [docs/deployment.md](docs/deployment.md) | Production deployment (systemd, Nginx, HAProxy/WireGuard, `/var/log/bangbang` logrotate, Postgres backups) |
| [docs/r2-asset-sync.md](docs/r2-asset-sync.md) | Syncing Flash assets to Cloudflare R2, custom domain/CORS setup, and cache purging |
| [deploy/LAUNCH_CHECKLIST.md](deploy/LAUNCH_CHECKLIST.md) | Pre-launch security, database, load-test, and observability checklist |
| [GLOSSARY.md](GLOSSARY.md) | Domain terminology used across code and docs |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Contributor workflow and PR checklist |
| [SECURITY.md](SECURITY.md) | Vulnerability reporting and hardening rules |

---

## License

Licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)** — see [LICENSE](LICENSE).

---

## Tiếng Việt

### Tổng quan

**BangBang Server** là mã nguồn game server viết hoàn toàn bằng **Go** cho **BangBang Flash Client**, sử dụng **Sixcube TCP** (`:49119`), **Flash Socket Policy** (`:41843`), **HTTP CAPI** (`:19083`), **PostgreSQL 16+** và phân phối tài nguyên client mặc định qua **Cloudflare R2** (`https://assets.ttuanthanh.tech`).

> **Lưu ý bản quyền:** Repository chỉ chứa mã nguồn server, dữ liệu cấu hình XML/JSON và giao diện web tối giản (`www/index.html`, `www/admin/buff/`), không phân phối các file SWF/DAT có bản quyền.

### Chạy nhanh cục bộ

```bash
# 1. Khởi động PostgreSQL 16 qua Docker
docker compose up -d postgres

# 2. Tạo file cấu hình local và chạy server
cp .env.example .env
./run.sh
```

- Mở Flash client trỏ tới `http://127.0.0.1:19083/`.
- Để tắt R2 hoặc trỏ sang bucket R2 của bạn, chỉnh `BB_ASSET_R2_URL` trong `.env` (xem [docs/configuration.md](docs/configuration.md)).
- Để bật **Web Buff** cục bộ (`http://127.0.0.1:19083/admin/buff/`), đặt `BB_ENABLE_ADMIN_BUFF=true` trong `.env` và dùng khóa tự sinh trong `data/admin_buff.key`.
- Xem thêm: [Kiến trúc hệ thống](docs/architecture.md), [Cấu hình](docs/configuration.md), [Triển khai Production](docs/deployment.md), [Đồng bộ R2](docs/r2-asset-sync.md).
