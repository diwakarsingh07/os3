#!/usr/bin/env python3
"""Lightweight Star OS HUD backend (stdlib only, <15 MB RAM)."""

import json
import os
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HUD_DIR = Path(__file__).resolve().parent
STAR_DIR = HUD_DIR.parent.parent
UID = os.getuid() if hasattr(os, "getuid") else 1000
TELEM_PATH = Path(f"/run/user/{UID}/star-telem.jsonl")


def read_latest_telem() -> dict:
    if not TELEM_PATH.exists():
        return {
            "cpu_pct": 0.0,
            "ram_used_mb": 0,
            "ram_total_mb": 4096,
            "temp_c": 42.0,
            "rx_kbps": 0,
            "tx_kbps": 0,
            "tcp_sockets": 0,
        }
    try:
        lines = TELEM_PATH.read_text().strip().splitlines()
        return json.loads(lines[-1]) if lines else {}
    except Exception:
        return {}


class HudHandler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        return  # Keep stdout clean

    def _send_json(self, data: dict, code: int = 200):
        body = json.dumps(data).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/api/telemetry":
            self._send_json(read_latest_telem())
            return
        if self.path == "/" or self.path == "/index.html":
            html = (HUD_DIR / "index.html").read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
            return
        self.send_error(404)

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        payload = json.loads(self.rfile.read(length) or b"{}")

        if self.path == "/api/action":
            act = payload.get("action", "")
            cmds = {
                "terminal": ["kitty"],
                "arsenal": [str(STAR_DIR / "hud" / "star-launcher.sh")],
                "browser": ["librewolf"],
                "tor": [str(STAR_DIR / "browser" / "star-tor-toggle.sh")],
                "jarvis": ["kitty", "-e", "python3", str(STAR_DIR / "jarvis" / "jarvis_core.py")],
            }
            if act in cmds:
                subprocess.Popen(cmds[act], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                self._send_json({"ok": True, "launched": act})
                return
        self._send_json({"ok": False}, 400)


if __name__ == "__main__":
    server = ThreadingHTTPServer(("127.0.0.1", 7777), HudHandler)
    print("[STAR HUD] Serving on http://127.0.0.1:7777")
    server.serve_forever()
