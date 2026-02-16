#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE_GPU="${REPO_ROOT}/docker/docker_compose.yaml"
COMPOSE_CPU="${REPO_ROOT}/docker/docker_compose_cpu.yaml"

has_nvidia_runtime() {
  docker info --format '{{json .Runtimes}}' 2>/dev/null | grep -q 'nvidia'
}

has_nvidia_device() {
  [[ -e /dev/nvidia0 ]] || [[ -e /dev/nvidiactl ]]
}

if has_nvidia_runtime || has_nvidia_device; then
  exec docker compose -f "${COMPOSE_GPU}" "$@"
else
  exec docker compose -f "${COMPOSE_CPU}" "$@"
fi
