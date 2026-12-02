#!/usr/bin/env bash
set -euo pipefail

PROFILE_DIR=$(find "$HOME/.librewolf" -maxdepth 1 -type d -name "*.default*" | head -n1)
USER_JS="$PROFILE_DIR/user.js"
STATE_FILE="/tmp/star-tor-mode"

if [[ -f "$STATE_FILE" ]]; then
    sed -i '/network.proxy\./d' "$USER_JS"
    rm -f "$STATE_FILE"
    notify-send "STAR BROWSER" "Routing: DIRECT (DoH Quad9)"
else
    cat >> "$USER_JS" <<'EOF'
user_pref("network.proxy.type", 1);
user_pref("network.proxy.socks", "127.0.0.1");
user_pref("network.proxy.socks_port", 9050);
user_pref("network.proxy.socks_remote_dns", true);
EOF
    touch "$STATE_FILE"
    notify-send "STAR BROWSER" "Routing: TOR SOCKS5 (127.0.0.1:9050)"
fi
