#!/usr/bin/env bash
set -euo pipefail

CATALOG="${STAR_OS_DIR:-$HOME/star-os}/arsenal/categories.json"
CHOICE=$(jq -r '.categories[] | .label as $cat | .tools[] | "[\($cat)] \(.)"' "$CATALOG" \
  | wofi --dmenu --prompt "STAR ARSENAL")

TOOL=$(echo "$CHOICE" | awk '{print $NF}')
[[ -z "$TOOL" ]] && exit 0

if command -v "$TOOL" >/dev/null 2>&1; then
    exec kitty -e "$TOOL"
else
    exec kitty -e bash -c "echo '[!] $TOOL not installed. Run: sudo pacman -S $TOOL'; read -n 1"
fi
