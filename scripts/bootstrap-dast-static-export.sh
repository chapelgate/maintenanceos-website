#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ ! -f out/index.html ]]; then
  npm run build
fi
PORT="${PORT:-4173}"
HOST="${HOST:-127.0.0.1}"
exec node scripts/static-export-serve.mjs --host "$HOST" --port "$PORT" --root "$ROOT/out"