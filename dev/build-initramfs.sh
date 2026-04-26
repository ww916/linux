#!/usr/bin/env bash
set -euo pipefail

# Build minimal busybox initramfs and export to out/initramfs.cpio.gz.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${REPO_ROOT}/out"
ROOTFS="$(mktemp -d /tmp/initramfs-root-XXXXXX)"

log() {
	echo "[$(date '+%H:%M:%S')] [build-initramfs] $*"
}

run_quiet() {
	local desc="$1"
	shift
	local cmd_log
	cmd_log="$(mktemp /tmp/build-initramfs-cmd-XXXXXX.log)"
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
	log "cleanup temp dir: ${ROOTFS:-<unset>}"
	rm -rf "${ROOTFS:-}" 2>/dev/null || true
}
trap cleanup EXIT

log "repo root: ${REPO_ROOT}"
log "temp rootfs dir: ${ROOTFS}"
log "prepare rootfs layout"
mkdir -p "${ROOTFS}"/{bin,sbin,etc,proc,sys,usr/bin,usr/sbin,dev}
log "copy busybox and create applet links"
cp /usr/bin/busybox "${ROOTFS}/bin/busybox"
for x in sh mount echo uname dmesg ls cat; do
	ln -sf /bin/busybox "${ROOTFS}/bin/${x}"
done

log "create minimal device nodes"
mknod -m 600 "${ROOTFS}/dev/console" c 5 1
mknod -m 666 "${ROOTFS}/dev/null" c 1 3

log "write init script"
cat > "${ROOTFS}/init" << 'EOF'
#!/bin/sh
mount -t proc none /proc
mount -t sysfs none /sys
mount -t devtmpfs none /dev
echo "=== Booted custom kernel with initramfs ==="
exec /bin/sh
EOF
chmod +x "${ROOTFS}/init"

mkdir -p "${OUT}"
cd "${ROOTFS}"
log "pack initramfs archive"
run_quiet "initramfs archive packing" bash -c \
	'find . -print0 | cpio --null -o --format=newc | gzip -9 > "$1"' _ "${OUT}/initramfs.cpio.gz"
log "initramfs ready"
ls -lh "${OUT}/initramfs.cpio.gz"
