#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

IMAGE_NAME="${IMAGE_NAME:-openim-server:local}"
CONTAINER_NAME="${CONTAINER_NAME:-openim-server}"
API_PORT="${API_PORT:-10002}"
WS_PORT="${WS_PORT:-10001}"
DETACH=true
NO_CACHE=false
MOUNT_OUTPUT="${MOUNT_OUTPUT:-false}"

usage() {
  cat <<'EOF'
Usage:
  bash scripts/docker_rebuild_run.sh [--no-cache] [--foreground]

Options:
  --no-cache    Build image without Docker cache.
  --foreground  Run container in foreground mode.

Environment variables:
  IMAGE_NAME      Docker image name (default: openim-server:local)
  CONTAINER_NAME  Docker container name (default: openim-server)
  API_PORT        Host port mapped to container 10002 (default: 10002)
  WS_PORT         Host port mapped to container 10001 (default: 10001)
  MOUNT_OUTPUT    Mount host ./_output to container (default: false)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-cache)
      NO_CACHE=true
      shift
      ;;
    --foreground)
      DETACH=false
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if ! command -v docker >/dev/null 2>&1; then
  echo "docker command not found. Please install Docker first." >&2
  exit 1
fi

if [[ ! -f "${PROJECT_ROOT}/Dockerfile" ]]; then
  echo "Dockerfile not found under ${PROJECT_ROOT}" >&2
  exit 1
fi

echo "[1/3] Building image: ${IMAGE_NAME}"
if [[ "${NO_CACHE}" == "true" ]]; then
  docker build --no-cache -t "${IMAGE_NAME}" "${PROJECT_ROOT}"
else
  docker build -t "${IMAGE_NAME}" "${PROJECT_ROOT}"
fi

if docker ps -a --format '{{.Names}}' | grep -qx "${CONTAINER_NAME}"; then
  echo "[2/3] Removing old container: ${CONTAINER_NAME}"
  docker rm -f "${CONTAINER_NAME}" >/dev/null
else
  echo "[2/3] No old container found, skip remove"
fi

echo "[3/3] Starting container: ${CONTAINER_NAME}"
if [[ "${DETACH}" == "true" ]]; then
  if [[ "${MOUNT_OUTPUT}" == "true" ]]; then
    docker run -d \
      --name "${CONTAINER_NAME}" \
      --restart unless-stopped \
      -p "${WS_PORT}:10001" \
      -p "${API_PORT}:10002" \
      -v "${PROJECT_ROOT}/config:/openim-server/config" \
      -v "${PROJECT_ROOT}/start-config.yml:/openim-server/start-config.yml" \
      -v "${PROJECT_ROOT}/_output:/openim-server/_output" \
      --add-host=host.docker.internal:host-gateway \
      "${IMAGE_NAME}"
  else
    docker run -d \
      --name "${CONTAINER_NAME}" \
      --restart unless-stopped \
      -p "${WS_PORT}:10001" \
      -p "${API_PORT}:10002" \
      -v "${PROJECT_ROOT}/config:/openim-server/config" \
      -v "${PROJECT_ROOT}/start-config.yml:/openim-server/start-config.yml" \
      --add-host=host.docker.internal:host-gateway \
      "${IMAGE_NAME}"
  fi
else
  if [[ "${MOUNT_OUTPUT}" == "true" ]]; then
    docker run \
      --name "${CONTAINER_NAME}" \
      --restart unless-stopped \
      -p "${WS_PORT}:10001" \
      -p "${API_PORT}:10002" \
      -v "${PROJECT_ROOT}/config:/openim-server/config" \
      -v "${PROJECT_ROOT}/start-config.yml:/openim-server/start-config.yml" \
      -v "${PROJECT_ROOT}/_output:/openim-server/_output" \
      --add-host=host.docker.internal:host-gateway \
      "${IMAGE_NAME}"
  else
    docker run \
      --name "${CONTAINER_NAME}" \
      --restart unless-stopped \
      -p "${WS_PORT}:10001" \
      -p "${API_PORT}:10002" \
      -v "${PROJECT_ROOT}/config:/openim-server/config" \
      -v "${PROJECT_ROOT}/start-config.yml:/openim-server/start-config.yml" \
      --add-host=host.docker.internal:host-gateway \
      "${IMAGE_NAME}"
  fi
fi

if [[ "${DETACH}" == "true" ]]; then
  echo
  echo "Container started in background."
  echo "Check logs: docker logs -f ${CONTAINER_NAME}"
  echo "Check status: docker exec ${CONTAINER_NAME} mage check"
fi
