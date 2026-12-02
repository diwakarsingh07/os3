#!/usr/bin/env bash
set -euo pipefail

# Hook BlackArch repository without installing heavy tools yet
curl -fsSL -O https://blackarch.org/strap.sh
chmod +x strap.sh
sudo ./strap.sh
rm -f strap.sh
sudo pacman -Sy

echo "[+] BlackArch repository hooked. Use arsenal/install-arsenal.sh later to install tools."
