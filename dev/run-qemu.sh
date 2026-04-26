#!/usr/bin/env bash
set -euo pipefail

# Run qemu-system-aarch64 with out/Image and out/initramfs.cpio.gz.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${REPO_ROOT}/out"
IMAGE="${OUT}/Image"
INITRAMFS="${OUT}/initramfs.cpio.gz"

log() {
	echo "[$(date '+%H:%M:%S')] [run-qemu] $*"
}

if [[ ! -f "${IMAGE}" ]]; then
	echo "missing kernel image: ${IMAGE}" >&2
	echo "run: ./dev/build-image.sh" >&2
	exit 1
fi

if [[ ! -f "${INITRAMFS}" ]]; then
	echo "missing initramfs: ${INITRAMFS}" >&2
	echo "run: ./dev/build-initramfs.sh" >&2
	exit 1
fi

log "starting qemu-system-aarch64"
log "image: ${IMAGE}"
log "initramfs: ${INITRAMFS}"

exec qemu-system-aarch64 \
	-machine virt \
	-cpu cortex-a72 \
	-m 1024 \
	-kernel "${IMAGE}" \
	-initrd "${INITRAMFS}" \
	-append "console=ttyAMA0 rdinit=/init loglevel=8 ignore_loglevel panic=-1" \
	-nographic -no-reboot -nic none
