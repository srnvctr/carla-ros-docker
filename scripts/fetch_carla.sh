#!/usr/bin/env bash
set -euo pipefail

CARLA_VERSION="${CARLA_VERSION:-0.9.16}"
CARLA_URL="${CARLA_URL:-https://carla-releases.s3.us-east-005.backblazeb2.com/Linux/CARLA_${CARLA_VERSION}.tar.gz}"
CARLA_PROJECT_ROOT="${CARLA_PROJECT_ROOT:-$HOME/CARLA/CARLA_PROJECT_MIGRATE}"
TARGET_DIR="${CARLA_PROJECT_ROOT}/CARLA_${CARLA_VERSION}"
ARCHIVE="${CARLA_PROJECT_ROOT}/CARLA_${CARLA_VERSION}.tar.gz"

mkdir -p "${CARLA_PROJECT_ROOT}"

if [ -d "${TARGET_DIR}" ]; then
  echo "CARLA already exists at ${TARGET_DIR}"
  exit 0
fi

if ! command -v wget >/dev/null 2>&1; then
  echo "wget not found. Install it first (e.g., sudo apt-get install wget)."
  exit 1
fi

echo "Downloading ${CARLA_URL}..."
wget -O "${ARCHIVE}" "${CARLA_URL}"

mkdir -p "${TARGET_DIR}"

tar -xzf "${ARCHIVE}" -C "${TARGET_DIR}"

rm -f "${ARCHIVE}"

echo "CARLA extracted to ${TARGET_DIR}"
