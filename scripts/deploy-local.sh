#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPLOY_DIR="${DEPLOY_DIR:-/opt/bangbang-server}"

echo "==> Source: $SRC_DIR"
echo "==> Deploy target: $DEPLOY_DIR"

mkdir -p "$DEPLOY_DIR/data" "$DEPLOY_DIR/www" "$DEPLOY_DIR/logs/archive"

cd "$SRC_DIR"

echo "==> Building bangbang-server binary..."
go build -o "$DEPLOY_DIR/bangbang-server.new" ./cmd/bangbang-server
chmod 755 "$DEPLOY_DIR/bangbang-server.new"

echo "==> Syncing gamedata & web shell..."
rsync -a --delete "$SRC_DIR/data/xmlpack/" "$DEPLOY_DIR/data/xmlpack/"
rsync -a --delete "$SRC_DIR/data/gamedata/" "$DEPLOY_DIR/data/gamedata/"
rsync -a --delete "$SRC_DIR/www/" "$DEPLOY_DIR/www/"

if [[ -f "$DEPLOY_DIR/bangbang-server" ]]; then
  cp -a "$DEPLOY_DIR/bangbang-server" "$DEPLOY_DIR/bangbang-server.prev"
fi

echo "==> Swapping binary atomically..."
mv -f "$DEPLOY_DIR/bangbang-server.new" "$DEPLOY_DIR/bangbang-server"

echo "==> Build & stage complete."
echo "    New binary: $DEPLOY_DIR/bangbang-server"
echo "    Previous backup: $DEPLOY_DIR/bangbang-server.prev"
echo "    Restart your service manually when ready (e.g. sudo systemctl restart bangbang.service)."
