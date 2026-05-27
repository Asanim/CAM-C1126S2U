#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
MODE="${1:-dry-run}"
FORCE="${2:-}"

BUILD_DIR="${ROOT_DIR}/build"
ARTIFACT_DIR="${BUILD_DIR}/artifacts"

if [[ "${MODE}" == "apply" && "${FORCE}" != "--force" ]]; then
  if [[ ! -d "${ARTIFACT_DIR}" ]]; then
    echo "[cleanup] abort: expected package artifacts under ${ARTIFACT_DIR}"
    echo "[cleanup] run packaging first or re-run with: apply --force"
    exit 1
  fi

  if ! find "${ARTIFACT_DIR}" -maxdepth 1 \( -name "*.deb" -o -name "*.tar.gz" \) | grep -q .; then
    echo "[cleanup] abort: no .deb/.tar.gz artifacts found in ${ARTIFACT_DIR}"
    echo "[cleanup] run packaging first or re-run with: apply --force"
    exit 1
  fi
fi

TARGETS=(
  "lib"
  "3rdparty"
  "third-party"
  "include/opencv2"
  "include/curl"
  "include/libavcodec"
  "include/libavdevice"
  "include/libavfilter"
  "include/libavformat"
  "include/libavutil"
  "include/libpostproc"
  "include/libswresample"
  "include/libswscale"
)

echo "[cleanup] mode=${MODE}"
for rel in "${TARGETS[@]}"; do
  abs="${ROOT_DIR}/${rel}"
  if [[ -e "${abs}" ]]; then
    if [[ "${MODE}" == "apply" ]]; then
      git -C "${ROOT_DIR}" rm -r --cached "${rel}" 2>/dev/null || true
      rm -rf "${abs}"
      echo "removed: ${rel}"
    else
      echo "would remove: ${rel}"
    fi
  fi
done

echo "done. review with: git -C \"${ROOT_DIR}\" status"
