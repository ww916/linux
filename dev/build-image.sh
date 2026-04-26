#!/usr/bin/env bash
set -euo pipefail

# Build arm64 kernel Image in a clean temp tree and export to out/Image.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${REPO_ROOT}/out"
BUILD="$(mktemp -d /tmp/kbuild-XXXXXX)"

log() {
	echo "[$(date '+%H:%M:%S')] [build-image] $*"
}

run_quiet() {
	local desc="$1"
	shift
	local cmd_log
	cmd_log="$(mktemp /tmp/build-image-cmd-XXXXXX.log)"
	if "$@" >"${cmd_log}" 2>&1; then
		rm -f "${cmd_log}"
		return 0
	fi
	log "ERROR: ${desc} failed; command output follows"
	cat "${cmd_log}" >&2
	rm -f "${cmd_log}"
	exit 1
}

cleanup() {
	log "cleanup temp dir: ${BUILD:-<unset>}"
	rm -rf "${BUILD:-}" 2>/dev/null || true
}
trap cleanup EXIT

log "repo root: ${REPO_ROOT}"
log "temp build dir: ${BUILD}"
log "copy source tree to temp build dir"
cp -a "${REPO_ROOT}/." "${BUILD}/"
cd "${BUILD}"

log "run mrproper"
run_quiet "mrproper" make ARCH=arm64 mrproper
log "generate defconfig"
run_quiet "defconfig" make ARCH=arm64 defconfig
log "build kernel Image with $(nproc) threads"
run_quiet "kernel Image build" make -j"$(nproc)" ARCH=arm64 Image

mkdir -p "${OUT}"
cp arch/arm64/boot/Image "${OUT}/Image"
log "kernel Image ready"
ls -lh "${OUT}/Image"
