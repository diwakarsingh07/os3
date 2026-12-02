#!/usr/bin/env bash
set -euo pipefail

# Minimal Arch Linux base + Intel 11th Gen Tiger Lake iGPU + Hyprland HUD deps
sudo pacman -Syu --needed \
  hyprland xdg-desktop-portal-hyprland \
  mesa vulkan-intel intel-media-driver \
  kitty wofi waybar grim slurp wl-clipboard \
  ttf-jetbrains-mono-nerd pipewire pipewire-pulse \
  networkmanager macchanger nftables jq base-devel git \
  python python-pip nodejs npm

echo "[+] Star OS minimal base installed."
