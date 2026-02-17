#!/usr/bin/env bash

set -euo pipefail

CONTAINER_NAME="${CONTAINER_NAME:-openim-server}"
FOLLOW=false
TAIL_LINES=200
RUN_CHECK=false

usage() {
  cat <<'EOF'
Usage:
  bash scripts/docker_logs.sh [--follow] [--tail N] [--check]

Options:
  --follow     Follow logs output.
  --tail N     Show last N lines (default: 200).
  --check      Run "mage check" inside container after showing logs.

Environment variables:
  CONTAINER_NAME  Docker container name (default: openim-server)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --follow)
      FOLLOW=true
      shift
      ;;
    --tail)
      if [[ $# -lt 2 ]]; then
        echo "Missing value for --tail" >&2
        exit 1
      fi
      TAIL_LINES="$2"
      shift 2
      ;;
    --check)
      RUN_CHECK=true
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

if ! docker ps -a --format '{{.Names}}' | grep -qx "${CONTAINER_NAME}"; then
  echo "Container not found: ${CONTAINER_NAME}" >&2
  exit 1
fi

LOG_ARGS=(--tail "${TAIL_LINES}")
if [[ "${FOLLOW}" == "true" ]]; then
  LOG_ARGS+=(-f)
fi

docker logs "${LOG_ARGS[@]}" "${CONTAINER_NAME}"

if [[ "${RUN_CHECK}" == "true" ]]; then
  echo
  echo "Running mage check in container: ${CONTAINER_NAME}"
  docker exec "${CONTAINER_NAME}" mage check
fi
