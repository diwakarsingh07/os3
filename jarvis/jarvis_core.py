#!/usr/bin/env python3
"""JARVIS Core: Lightweight AI Orchestrator for Star OS."""

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
import requests

BOSS_NAME = "Diwakar"  # Permanent, non-changeable Star OS admin/boss identity
STAR_DIR = Path(os.environ.get("STAR_OS_DIR", Path.home() / "star-os"))
TELEM_PATH = Path(f"/run/user/{os.getuid()}/star-telem.jsonl")
CATALOG_PATH = STAR_DIR / "arsenal" / "categories.json"

GROQ_API_KEY = os.environ.get("GROQ_API_KEY", "")
GROQ_MODEL = os.environ.get("JARVIS_GROQ_MODEL", "llama-3.3-70b-versatile")
OLLAMA_URL = os.environ.get("JARVIS_OLLAMA_URL", "http://127.0.0.1:11434/api/chat")
OLLAMA_MODEL = os.environ.get("JARVIS_OLLAMA_MODEL", "llama3.2:3b")


def get_telemetry() -> dict:
    """Read latest JSON line from star-telem C daemon."""
    if not TELEM_PATH.exists():
        return {"error": "telemetry daemon not running"}
    try:
        lines = TELEM_PATH.read_text().strip().splitlines()
        return json.loads(lines[-1]) if lines else {"error": "no telemetry yet"}
    except Exception as exc:
        return {"error": str(exc)}


def load_allowed_tools() -> set[str]:
    """Load allowlisted security tools from arsenal/categories.json."""
    if not CATALOG_PATH.exists():
        return set()
    data = json.loads(CATALOG_PATH.read_text())
    return {t for cat in data.get("categories", []) for t in cat.get("tools", [])}


def browser_open(url: str, use_tor: bool = False) -> str:
    """Open URL in hardened LibreWolf, optionally toggling Tor SOCKS5."""
    if use_tor and not Path("/tmp/star-tor-mode").exists():
        subprocess.run([str(STAR_DIR / "browser" / "star-tor-toggle.sh")], check=False)
    subprocess.Popen(["librewolf", url], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return f"Opened {url} in LibreWolf (tor={use_tor})."


def run_arsenal(tool: str, args: list[str] | None = None) -> str:
    """Launch an allowlisted security tool inside a kitty HUD terminal."""
    allowed = load_allowed_tools()
    if tool not in allowed:
        return f"Blocked: '{tool}' is not in arsenal/categories.json."
    if not shutil.which(tool):
        return f"Tool '{tool}' is not installed yet. Run arsenal/install-arsenal.sh."
    cmd = ["kitty", "-e", tool] + (args or [])
    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return f"Launched {tool} {' '.join(args or [])}".strip()


def hypr_dispatch(action: str) -> str:
    """Send a Hyprland compositor dispatch command."""
    res = subprocess.run(["hyprctl", "dispatch", action], capture_output=True, text=True)
    return res.stdout.strip() or res.stderr.strip()


SYSTEM_PROMPT = (
    f"You are JARVIS, the Star OS tactical AI serving your permanent boss, {BOSS_NAME}. "
    f"Always address the admin as {BOSS_NAME}. Reply ONLY with JSON: "
    '{"reply": "<short response>", "action": "<none|telemetry|browser|arsenal|hypr>", "params": {}}.\n'
    "Actions:\n"
    "- telemetry: {}\n"
    '- browser: {"url": "https://...", "use_tor": false}\n'
    '- arsenal: {"tool": "<name>", "args": []}\n'
    '- hypr: {"dispatch": "<hyprctl dispatch arg>"}'
)


def query_llm(prompt: str) -> dict:
    """Query Groq if GROQ_API_KEY is set, otherwise fall back to local Ollama."""
    telem = get_telemetry()
    user_msg = f"Telemetry: {json.dumps(telem)}\nUser: {prompt}"

    if GROQ_API_KEY:
        resp = requests.post(
            "https://api.groq.com/openai/v1/chat/completions",
            headers={"Authorization": f"Bearer {GROQ_API_KEY}"},
            json={
                "model": GROQ_MODEL,
                "messages": [
                    {"role": "system", "content": SYSTEM_PROMPT},
                    {"role": "user", "content": user_msg},
                ],
                "temperature": 0.2,
                "response_format": {"type": "json_object"},
            },
            timeout=15,
        )
        resp.raise_for_status()
        return json.loads(resp.json()["choices"][0]["message"]["content"])

    resp = requests.post(
        OLLAMA_URL,
        json={
            "model": OLLAMA_MODEL,
            "messages": [
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": user_msg},
            ],
            "stream": False,
            "format": "json",
        },
        timeout=30,
    )
    resp.raise_for_status()
    return json.loads(resp.json()["message"]["content"])


def dispatch_intent(prompt: str) -> str:
    """Parse user intent via LLM and execute the corresponding Star OS hook."""
    data = query_llm(prompt)
    action = data.get("action", "none")
    params = data.get("params", {})
    reply = data.get("reply", "")

    if action == "telemetry":
        return f"{reply}\n{json.dumps(get_telemetry(), indent=2)}"
    if action == "browser":
        return f"{reply}\n{browser_open(params.get('url', 'about:blank'), params.get('use_tor', False))}"
    if action == "arsenal":
        return f"{reply}\n{run_arsenal(params.get('tool', ''), params.get('args', []))}"
    if action == "hypr":
        return f"{reply}\n{hypr_dispatch(params.get('dispatch', ''))}"
    return reply


def main() -> None:
    if len(sys.argv) > 1:
        print(dispatch_intent(" ".join(sys.argv[1:])))
        return

    print(f"[JARVIS ONLINE — Boss: {BOSS_NAME}] Type command (or 'exit'):")
    while True:
        try:
            line = input("JARVIS> ").strip()
            if line.lower() in {"exit", "quit"}:
                break
            if line:
                print(dispatch_intent(line))
        except (KeyboardInterrupt, EOFError):
            break


if __name__ == "__main__":
    main()
