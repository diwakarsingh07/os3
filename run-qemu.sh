#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ISO="${1:-$SCRIPT_DIR/iso-build/live-image-amd64.hybrid.iso}"

if [[ ! -f "$ISO" ]]; then
    echo "[!] ISO not found at: $ISO"
    echo "    Build it first on Kali: sudo bash build-iso.sh"
    exit 1
fi

KVM_ARGS=""
VGA_DEV="std"
if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    KVM_ARGS="-enable-kvm -cpu host"
    VGA_DEV="virtio"
else
    echo "[!] /dev/kvm not accessible; using -vga std for software emulation."
fi

exec qemu-system-x86_64 \
  $KVM_ARGS \
  -m 1536 \
  -smp 2 \
  -vga "$VGA_DEV" \
  -display gtk \
  -netdev user,id=net0 \
  -device virtio-net-pci,netdev=net0 \
  -cdrom "$ISO" \
  -boot d
