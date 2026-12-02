#!/usr/bin/env bash
set -euo pipefail

# Star OS Live ISO Builder (run on Kali / Debian amd64 with sudo)
# Requires: sudo apt install live-build debootstrap gcc libc6-dev

if [[ "$(id -u)" -ne 0 ]]; then
    echo "[!] Run as root: sudo bash build-iso.sh"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/iso-build"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

rm -rf config

lb config \
  --mode kali \
  --distribution kali-rolling \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --iso-volume "STAR_OS_LIVE" \
  --debian-installer none \
  --updates false \
  --security false \
  --archive-areas "main contrib non-free non-free-firmware" \
  --parent-mirror-bootstrap http://http.kali.org/kali \
  --parent-mirror-chroot http://http.kali.org/kali \
  --parent-mirror-binary http://http.kali.org/kali \
  --mirror-bootstrap http://http.kali.org/kali \
  --mirror-chroot http://http.kali.org/kali \
  --mirror-binary http://http.kali.org/kali \
  --bootappend-live "boot=live components username=diwakar"

# 1. Package list (lightweight base, no heavy hacking tools yet)
mkdir -p config/package-lists
cat > config/package-lists/star-os.list.chroot <<'EOF'
hyprland
xdg-desktop-portal-hyprland
kitty
wofi
waybar
lightdm
firefox-esr
mesa-vulkan-drivers
intel-media-va-driver
nftables
macchanger
tor
torsocks
network-manager
jq
python3
python3-requests
libnotify-bin
fonts-jetbrains-mono
curl
xdg-utils
EOF

# 2. Compile C telemetry binary into chroot
CHROOT="config/includes.chroot"
mkdir -p "$CHROOT/usr/local/bin" "$CHROOT/etc/sysctl.d" "$CHROOT/etc/systemd/system" \
         "$CHROOT/opt/star-os" "$CHROOT/etc/skel/.config/hypr" \
         "$CHROOT/etc/firefox-esr/policies"

gcc -O2 -Wall -Wextra -Werror "$SCRIPT_DIR/telemetry/star-telem.c" -o "$CHROOT/usr/local/bin/star-telem"
chmod +x "$CHROOT/usr/local/bin/star-telem"

# 3. Copy hardening, HUD, browser, arsenal & JARVIS into /opt/star-os
cp -r "$SCRIPT_DIR/hardening" "$SCRIPT_DIR/hud" "$SCRIPT_DIR/browser" \
      "$SCRIPT_DIR/arsenal" "$SCRIPT_DIR/jarvis" "$CHROOT/opt/star-os/"

cp "$SCRIPT_DIR/hardening/99-star-hardening.conf" "$CHROOT/etc/sysctl.d/99-star-hardening.conf"
cp "$SCRIPT_DIR/hardening/nftables.conf" "$CHROOT/etc/nftables.conf"
cp "$SCRIPT_DIR/hardening/star-macspoof.sh" "$CHROOT/usr/local/bin/star-macspoof.sh"
chmod +x "$CHROOT/usr/local/bin/star-macspoof.sh"
cp "$SCRIPT_DIR/hardening/star-macspoof.service" "$CHROOT/etc/systemd/system/star-macspoof.service"
cp "$SCRIPT_DIR/hud/hypr/hyprland.conf" "$CHROOT/etc/skel/.config/hypr/hyprland.conf"
cp "$SCRIPT_DIR/browser/policies.json" "$CHROOT/etc/firefox-esr/policies/policies.json"

# 4. Permanent Boss Identity: Diwakar
cat > "$CHROOT/etc/star-boss.conf" <<'EOF'
STAR_BOSS=Diwakar
STAR_ADMIN_USER=diwakar
STAR_OS_NAME="Star OS"
EOF

# 5. Enable services inside live chroot
mkdir -p config/hooks/live
cat > config/hooks/live/01-star-setup.hook.chroot <<'EOF'
#!/bin/sh
set -e
systemctl enable nftables || true
systemctl enable star-macspoof.service || true
systemctl enable NetworkManager || true
systemctl enable tor || true
EOF
chmod +x config/hooks/live/01-star-setup.hook.chroot

lb build
echo "[+] ISO ready: $BUILD_DIR/live-image-amd64.hybrid.iso"
