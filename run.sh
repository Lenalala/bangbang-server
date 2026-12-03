#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

ENV_FILE="${BB_ENV_FILE:-}"
if [[ -z "$ENV_FILE" ]]; then
  if [[ "${BB_ENV:-}" == "production" && -f "$ROOT/.env.production" ]]; then
    ENV_FILE="$ROOT/.env.production"
  elif [[ -f "$ROOT/.env" ]]; then
    ENV_FILE="$ROOT/.env"
  fi
fi

if [[ -n "$ENV_FILE" && -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  . "$ENV_FILE"
  set +a
fi

export BB_DATABASE_URL="${BB_DATABASE_URL:-postgres://postgres:postgres@127.0.0.1:5432/bangbang?sslmode=disable}"
export BB_LOG_LEVEL="${BB_LOG_LEVEL:-info}"

if [[ ! -x "$ROOT/bangbang-server" ]]; then
  echo "Building bangbang-server..."
  go build -o "$ROOT/bangbang-server" ./cmd/bangbang-server
fi

exec "$ROOT/bangbang-server" "$@"
