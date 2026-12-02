#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo cp "$SCRIPT_DIR/99-star-hardening.conf" /etc/sysctl.d/99-star-hardening.conf
sudo sysctl --system
sudo cp "$SCRIPT_DIR/nftables.conf" /etc/nftables.conf
sudo systemctl enable --now nftables
sudo install -m 755 "$SCRIPT_DIR/star-macspoof.sh" /usr/local/bin/star-macspoof.sh
sudo cp "$SCRIPT_DIR/star-macspoof.service" /etc/systemd/system/star-macspoof.service
sudo systemctl daemon-reload
sudo systemctl enable --now star-macspoof.service

echo "[+] Star OS hardening active."
