#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ ! -f "${ROOT_DIR}/.env" ]]; then
  echo "Missing ${ROOT_DIR}/.env. Run bash scripts/install.sh first." >&2
  exit 1
fi

(
  cd "${ROOT_DIR}"
  docker compose up -d
)

echo "Services started."
