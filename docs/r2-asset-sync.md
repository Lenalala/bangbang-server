# Cloudflare R2 Asset Delivery & Sync

Static Flash client assets (`/rez/*`, `/assets/*`, `*.swf`, `*.dat`, `*.swz`, `mdlist.xml`, `crossdomain.xml`) are decoupled from the Go repository and served via **Cloudflare R2**.

By default (`internal/config/config.go`), **BangBang Server** points `BB_ASSET_R2_URL` to `https://assets.ttuanthanh.tech` (`AssetPreferR2=true`, `AssetR2Redirect=true`):
- On **loopback** (`127.0.0.1` / `localhost`), Go transparently proxies missing assets from R2.
- On **public domains**, Go returns a `302 Found` redirect to `BB_ASSET_R2_URL`.
- Dynamic endpoints (`/rez/server.cub`, `/rez/serverList.cub`, `/*.php`, `/api/*`) are always handled directly by Go and never redirected to R2.

---

## Hosting Your Own R2 Bucket

### 1. Configure Credentials

```bash
cp .env.r2.example .env.r2
# Fill in R2_BUCKET, R2_ENDPOINT, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY, R2_PUBLIC_URL
```

(`.env.r2` is gitignored and read only by `scripts/sync-assets.sh`.)

### 2. Sync Static Assets with `rclone`

[scripts/r2-assets.filter](../scripts/r2-assets.filter) restricts uploads to Flash client assets (`/rez/**`, `/assets/**`, `/*.dat`, `/*.swf`, `/*.swz`, `/mdlist.xml`, `/crossdomain.xml`) while excluding dynamic `/rez/server.cub` and `/rez/serverList.cub`.

```bash
# Preview files to upload
./scripts/sync-assets.sh push --dry-run

# Upload changed assets from www/ to R2
./scripts/sync-assets.sh push

# Check bucket size and probe R2_PUBLIC_URL/mdlist.xml
./scripts/sync-assets.sh verify
```

Other subcommands: `./scripts/sync-assets.sh status` and `./scripts/sync-assets.sh pull`.

### 3. Custom Domain & CORS Policy

1. In **Cloudflare Dashboard → R2 Object Storage → `<bucket>` → Settings → Public Access → Custom Domains**, connect a domain (e.g. `assets.example.com`).
2. Add a CORS rule under **Settings → CORS Policy**:
   ```json
   [
     {
       "AllowedOrigins": [
         "https://bangbang.example.com"
       ],
       "AllowedMethods": [
         "GET",
         "HEAD"
       ],
       "AllowedHeaders": [
         "*"
       ],
       "MaxAgeSeconds": 86400
     }
   ]
   ```
3. Set `BB_ASSET_R2_URL=https://assets.example.com` in your `.env` / `.env.production`.

### 4. Optional Edge Worker & Cache Purging

- For edge caching in front of R2 on your main domain, see [infra/r2-asset-worker/README.md](../infra/r2-asset-worker/README.md).
- After overwriting existing files (such as `mdlist.xml` or `.mo` translations) behind a Cloudflare custom domain, purge those exact URLs under **Cloudflare Dashboard → Caching → Configuration → Custom Purge**.
