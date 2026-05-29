#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGES_DIR="${ROOT_DIR}/images"

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

require_cmd docker

if ! docker info >/dev/null 2>&1; then
  echo "Docker daemon is not reachable." >&2
  exit 1
fi

for image_tar in "${IMAGES_DIR}/camofox-browser.tar" "${IMAGES_DIR}/camofox-mcp.tar"; do
  if [[ ! -f "${image_tar}" ]]; then
    echo "Missing image archive: ${image_tar}" >&2
    exit 1
  fi
done

echo "Loading local/camofox-browser:latest ..."
docker load -i "${IMAGES_DIR}/camofox-browser.tar"

echo "Loading local/camofox-mcp:latest ..."
docker load -i "${IMAGES_DIR}/camofox-mcp.tar"

if [[ ! -f "${ROOT_DIR}/.env" ]]; then
  cp "${ROOT_DIR}/.env.example" "${ROOT_DIR}/.env"
  echo "Created ${ROOT_DIR}/.env from template."
fi

echo
echo "Install complete."
echo "Next:"
echo "1. Edit ${ROOT_DIR}/.env and set CAMOFOX_HTTP_API_KEY"
echo "2. Run: bash scripts/start.sh"
