#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATE_TAG="$(date +%Y%m%d-%H%M%S)"
BUNDLE_NAME="camofox-offline-bundle-${DATE_TAG}"
DIST_DIR="${ROOT_DIR}/dist"
STAGE_DIR="${DIST_DIR}/${BUNDLE_NAME}"
ARCHIVE_PATH="${DIST_DIR}/${BUNDLE_NAME}.tar"

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing required command: $1" >&2
    exit 1
  }
}

require_cmd docker
require_cmd tar
require_cmd shasum

if ! docker image inspect local/camofox-browser:latest >/dev/null 2>&1; then
  echo "Missing image local/camofox-browser:latest" >&2
  exit 1
fi

if ! docker image inspect local/camofox-mcp:latest >/dev/null 2>&1; then
  echo "Missing image local/camofox-mcp:latest" >&2
  exit 1
fi

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/images" "${STAGE_DIR}/scripts"

cp "${ROOT_DIR}/deploy/offline/docker-compose.yml" "${STAGE_DIR}/docker-compose.yml"
cp "${ROOT_DIR}/deploy/offline/.env.example" "${STAGE_DIR}/.env.example"
cp "${ROOT_DIR}/deploy/offline/README.md" "${STAGE_DIR}/README.md"
cp "${ROOT_DIR}/deploy/offline/scripts/"*.sh "${STAGE_DIR}/scripts/"

chmod +x "${STAGE_DIR}/scripts/"*.sh

echo "Saving local/camofox-browser:latest ..."
docker save -o "${STAGE_DIR}/images/camofox-browser.tar" local/camofox-browser:latest

echo "Saving local/camofox-mcp:latest ..."
docker save -o "${STAGE_DIR}/images/camofox-mcp.tar" local/camofox-mcp:latest

{
  echo "Bundle: ${BUNDLE_NAME}"
  echo "GeneratedAt: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo
  echo "[images]"
  docker image inspect local/camofox-browser:latest --format 'local/camofox-browser:latest {{.Id}}'
  docker image inspect local/camofox-mcp:latest --format 'local/camofox-mcp:latest {{.Id}}'
} > "${STAGE_DIR}/manifest.txt"

(
  cd "${STAGE_DIR}"
  shasum -a 256 \
    docker-compose.yml \
    .env.example \
    README.md \
    manifest.txt \
    images/camofox-browser.tar \
    images/camofox-mcp.tar \
    scripts/install.sh \
    scripts/start.sh \
    scripts/stop.sh \
    scripts/status.sh > checksums.txt
)

rm -f "${ARCHIVE_PATH}"
(
  cd "${DIST_DIR}"
  tar -cf "${ARCHIVE_PATH##*/}" "${BUNDLE_NAME}"
)

echo
echo "Offline bundle created:"
echo "  Directory: ${STAGE_DIR}"
echo "  Archive:   ${ARCHIVE_PATH}"
