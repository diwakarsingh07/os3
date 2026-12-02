#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  --recon)     sudo pacman -S --needed nmap masscan amass theharvester sherlock ;;
  --web)       sudo pacman -S --needed burpsuite sqlmap ffuf nuclei metasploit ;;
  --wireless)  sudo pacman -S --needed aircrack-ng wifite kismet bettercap hcxdumptool ;;
  --forensics) sudo pacman -S --needed ghidra radare2 gdb volatility3 binwalk wireshark-qt ;;
  --all)       sudo pacman -S --needed blackarch ;;
  *)
    echo "Usage: $0 [--recon | --web | --wireless | --forensics | --all]"
    exit 1
    ;;
esac
