#!/usr/bin/env bash
set -euo pipefail

# One-shot wrapper: build Image + build initramfs + run QEMU.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log() {
	echo "[$(date '+%H:%M:%S')] [build-and-run] $*"
}

log "step 1/3: build kernel Image"
"${REPO_ROOT}/dev/build-image.sh"
log "step 2/3: build initramfs"
"${REPO_ROOT}/dev/build-initramfs.sh"
log "step 3/3: run qemu"
exec "${REPO_ROOT}/dev/run-qemu.sh"
