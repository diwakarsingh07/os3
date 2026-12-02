#!/usr/bin/env bash
set -euo pipefail

# Permanent, non-changeable OS Admin / Boss identity: Diwakar
BOSS_USER="diwakar"
BOSS_NAME="Diwakar"

if ! id "$BOSS_USER" >/dev/null 2>&1; then
    sudo useradd -m -G wheel -c "$BOSS_NAME" -s /bin/bash "$BOSS_USER"
    echo "[+] Created admin user: $BOSS_USER ($BOSS_NAME)"
    echo "[!] Set password for $BOSS_USER:"
    sudo passwd "$BOSS_USER"
else
    sudo usermod -c "$BOSS_NAME" -aG wheel "$BOSS_USER"
fi

# Grant wheel sudo privileges
echo "%wheel ALL=(ALL:ALL) ALL" | sudo tee /etc/sudoers.d/00-diwakar-boss >/dev/null
sudo chmod 440 /etc/sudoers.d/00-diwakar-boss

# Write immutable boss identity file
sudo tee /etc/star-boss.conf >/dev/null <<'EOF'
STAR_BOSS=Diwakar
STAR_ADMIN_USER=diwakar
STAR_OS_NAME="Star OS"
EOF
sudo chmod 444 /etc/star-boss.conf
sudo chattr +i /etc/star-boss.conf

echo "[+] Permanent Boss identity locked: $BOSS_NAME ($BOSS_USER) [immutable]"
