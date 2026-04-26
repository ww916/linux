#!/usr/bin/env bash
set -euo pipefail

# Generate compile_commands.json for stable F12/go-to-definition.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${REPO_ROOT}/out"
BUILD_DIR="${OUT}/kobj"
DB="${REPO_ROOT}/compile_commands.json"

log() {
	echo "[$(date '+%H:%M:%S')] [gen-compile-db] $*"
}

mkdir -p "${BUILD_DIR}"

log "prepare build tree at ${BUILD_DIR}"
# Keep this script independent from srctree cleanup. A fresh O= dir is enough.
rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"
make -C "${REPO_ROOT}" O="${BUILD_DIR}" ARCH=arm64 defconfig

# Build Image once in persistent O= dir so .cmd files exist for DB generation.
log "build Image to collect compilation commands"
make -C "${REPO_ROOT}" O="${BUILD_DIR}" ARCH=arm64 -j"$(nproc)" Image

log "generate compile_commands.json"
python3 "${REPO_ROOT}/scripts/clang-tools/gen_compile_commands.py" \
	-d "${BUILD_DIR}" \
	-o "${DB}"

log "done: ${DB}"
ls -lh "${DB}"
