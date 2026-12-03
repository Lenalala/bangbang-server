# BangBang R2 asset Worker

Worker đứng trước game: **Edge Cache → R2 → optional upstream fallback (tự lưu ngược vào R2)**.
Mọi request không phải asset (`.js`, `.css`, `.html`, `/html5/ws`, `/api/*`, ...) được chuyển thẳng về origin (Tunnel/VPS).

## Deploy

1. [wrangler.toml](wrangler.toml) đang dùng cấu hình mẫu cho `bangbang.example.com` (zone `example.com`) và bucket `bangbang-assets`; sửa theo domain và bucket của bạn.
2. Đăng nhập và deploy:
   ```bash
   cd infra/r2-asset-worker
   npx wrangler login
   npx wrangler deploy
   ```
3. Đảm bảo hostname `bangbang.example.com` đã trỏ về origin (Tunnel hoặc DNS proxied) và assets đã `./scripts/sync-assets.sh push` lên bucket.

## Kiểm tra

```bash
curl -I https://bangbang.example.com/mdlist.xml
```

- Lần đầu: `X-Asset-Source: r2` (hoặc `fallback` nếu R2 chưa có file và đã bật fallback).
- Lần sau: `CF-Cache-Status: HIT`.

## Bật/tắt fallback

Mặc định `ENABLE_UPSTREAM_FALLBACK = "false"`. Nếu muốn bật, đặt `ENABLE_UPSTREAM_FALLBACK = "true"` và điền `UPSTREAM_FALLBACK_URL` trong `wrangler.toml` rồi `npx wrangler deploy` lại.

## Test

```bash
npm test
```
