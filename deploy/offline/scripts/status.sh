#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/.env"

(
  cd "${ROOT_DIR}"
  docker compose ps
)

echo
echo "[browser health]"
(
  cd "${ROOT_DIR}"
  docker compose exec -T camofox-browser curl -fsS http://127.0.0.1:9377/health || true
)

if [[ -f "${ENV_FILE}" ]]; then
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
  if [[ -n "${CAMOFOX_HTTP_API_KEY:-}" ]]; then
    echo
    echo "[mcp initialize]"
    curl -sS -X POST 'http://127.0.0.1:3100/mcp' \
      -H "Authorization: Bearer ${CAMOFOX_HTTP_API_KEY}" \
      -H 'Content-Type: application/json' \
      -H 'Accept: application/json, text/event-stream' \
      --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"bundle-status","version":"1.0"}}}' || true
    echo
  fi
fi
