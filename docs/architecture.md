# Architecture

**BangBang Server** runs as a single Go process serving Flash client HTTP CAPI/web shells, Sixcube binary TCP, and Flash Socket Policy, backed by PostgreSQL 16+ and optional Cloudflare R2 asset delivery.

## System Topology

```mermaid
flowchart LR
    Client["Flash Client"] -->|":19083 HTTP / CAPI / Shell"| HTTP["httpserver"]
    Client -->|":49119 Binary TCP"| TCP["tcpbridge"]
    Client -->|":41843 Socket Policy"| Policy["Policy Listener"]
    Client -.->|"302 Redirect / Assets"| R2["Cloudflare R2 Bucket"]

    HTTP --> Auth["app/auth + session"]
    HTTP --> Economy["app/economy"]
    HTTP --> Static["assetServer + dynamic .cub"]
    Static -.->|"Loopback R2 Proxy"| R2

    TCP --> Lobby["app/lobby"]
    Lobby --> Rooms["app/rooms"]
    Lobby --> Chat["app/chat"]
    Lobby --> Quest["app/quest"]
    Lobby --> Economy
    Lobby --> Battle["app/battle"]

    Battle --> Arena["domain/arena + tanks + modes + bots"]
    Auth --> PG[("PostgreSQL 16+")]
    Economy --> PG
    Battle -->|"Commit on Match End"| PG
    Catalog["gamedata (XML / JSON)"] --> Lobby
    Catalog --> Arena
```

## Repository & Package Layout

| Path | Responsibility |
|---|---|
| `cmd/bangbang-server/` | Binary entry point (`main.go`) |
| `internal/bootstrap/` | Dependency wiring, Postgres pool + `goose` migrations, listeners, `/healthz`, `/readyz`, `/metrics`, `pprof`, graceful shutdown |
| `internal/config/` | CLI flags, `BB_*` env parsing, defaults, and URL/CIDR validation |
| `internal/gamedata/` | Immutable startup loader for `data/xmlpack/*.xml` and `data/gamedata/*` with `manifest.sha256` verification |
| `internal/protocol/` | Binary Sixcube frame codec (`C*` / `S*` packet encoders and decoders) |
| `internal/session/` | In-memory session cache with push invalidation and online profile registry |
| `internal/netutil/` | Trusted-proxy CIDR parsing and real client IP resolution |
| `internal/pycompat/` | Deterministic `OrderedMap`, `MT19937` RNG, and 60-digit `apd` decimal math |
| `internal/store/postgres/` | `pgxpool` setup, embedded `goose` runner, SQL queries (`queries/`), and generated `sqlcdb/` |
| `internal/domain/arena/` | Real-time arena event heap, actor lifecycle, HP/shield/buff engine, map objects, round resets |
| `internal/domain/tanks/` | 91 playable tank action kits |
| `internal/domain/modes/` | PvP modes (Death, Escort, Occupy, Base), PK rules, PvE chapters, World Boss NPC |
| `internal/domain/bots/` | 20 Bot AI profiles, lattice navigation, teamwork, and cosmetic rollouts |
| `internal/domain/combatmath/`, `geometry/`, `ranked/`, `vip/` | Deterministic damage math, map collision/LOS geometry, Elo ranking, and VIP tier rules |
| `internal/app/auth/` | Registration, login, Argon2id verification with bounded concurrency, per-IP/account rate limits |
| `internal/app/lobby/` | Hall display (`S1724`), garage, settings, friends, room bridging, `S1016` bootstrap |
| `internal/app/rooms/` | Room lifecycle, prebattle selection, PvP matchmaking queues |
| `internal/app/battle/` | Solo, shared multiplayer, PvE, and World Boss arena orchestration and end-of-match DB commits |
| `internal/app/economy/` | Atomic ledger, normal & cosmetic shops, boxes/roulette, boosters, crystals, guilds, mail, cashback, admin ops |
| `internal/app/chat/`, `quest/` | Channel/bugle/bulletin chat routing and quest tracking/grants |
| `internal/transport/httpserver/` | HTTP router, CAPI `/*.php` handlers, dynamic `.cub` XML, R2 asset proxy/redirect, hardening middleware, loopback Web Buff |
| `internal/transport/tcpbridge/` | Sixcube TCP server, PROXY protocol v1/v2 support, per-IP connection & rate guards, Flash socket policy server |
| `internal/transport/wsbridge/` | Legacy WebSocket bridge (kept for compatibility; Flash Sixcube TCP is primary) |
| `migrations/` | Embedded PostgreSQL schema migrations (`00001`–`00022`) |
| `data/` | Immutable XML (`xmlpack/`) and JSON/map bundles (`gamedata/`) |
| `www/` | Minimal web login shell (`index.html`), `crossdomain.xml`, `.cub` stubs, and Web Buff UI (`admin/buff/`) |

## Key Runtime Design Choices

1. **In-Memory Battles, Atomic Commit on Finish:** Active matches tick entirely in memory inside `domain/arena` and `app/battle` with deterministic event heaps, then commit rewards, ELO, match history, and PvE/World Boss records once when a match ends.
2. **120-Second Reconnect Grace:** Disconnected players retain their arena slot and session lease for up to 120 seconds before abandonment/forfeit triggers.
3. **Immutable Gamedata:** All static tables and battle maps load once at startup (`internal/gamedata`) and are verified against `data/gamedata/manifest.sha256`.
4. **Loopback-Isolated Admin:** `/admin/buff/*` and `/api/admin/*` are disabled unless `BB_ENABLE_ADMIN_BUFF=true`, require an admin key stored outside `www/` (`data/admin_buff.key`), and reject any request carrying reverse-proxy headers (`CF-Connecting-IP`, `Cf-Ray`, `X-Forwarded-For`, `X-Real-IP`, `Forwarded`) even when arriving via loopback tunnels.
