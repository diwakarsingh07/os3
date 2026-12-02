#!/usr/bin/env bash
set -euo pipefail

for iface in /sys/class/net/*; do
    dev=$(basename "$iface")
    if [[ "$dev" == wl* || "$dev" == en* ]]; then
        ip link set dev "$dev" down || true
        macchanger -r "$dev" >/dev/null 2>&1 || true
        ip link set dev "$dev" up || true
    fi
done
