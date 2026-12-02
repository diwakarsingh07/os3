#!/usr/bin/env bash
set -euo pipefail

sudo pacman -S --needed tor torsocks libnotify
if command -v paru >/dev/null 2>&1; then
    paru -S --needed librewolf-bin
elif command -v yay >/dev/null 2>&1; then
    yay -S --needed librewolf-bin
else
    echo "[!] Install yay or paru first, then run: yay -S librewolf-bin"
    exit 1
fi

sudo systemctl enable --now tor

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
sudo mkdir -p /etc/librewolf/policies
sudo cp "$SCRIPT_DIR/policies.json" /etc/librewolf/policies/policies.json

PROFILE_DIR=$(find "$HOME/.librewolf" -maxdepth 1 -type d -name "*.default*" 2>/dev/null | head -n1 || true)
if [[ -n "$PROFILE_DIR" ]]; then
    cp "$SCRIPT_DIR/user.js" "$PROFILE_DIR/user.js"
    echo "[+] Deployed user.js to $PROFILE_DIR"
else
    echo "[!] Launch LibreWolf once to generate profile, then copy browser/user.js into ~/.librewolf/*.default-release/"
fi
