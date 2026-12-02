#!/usr/bin/env python3
"""JARVIS Voice Hook: Bridges local STT/wake-word output to jarvis_core.dispatch_intent."""

import subprocess
import sys
from jarvis_core import dispatch_intent


def listen_and_dispatch() -> None:
    """
    Placeholder voice loop. Plug in vosk / faster-whisper / arecord here.
    Reads transcribed lines from stdin or a local STT pipe and dispatches them.
    """
    print("[JARVIS VOICE HOOK] Waiting for STT input stream...")
    for line in sys.stdin:
        text = line.strip()
        if not text:
            continue
        result = dispatch_intent(text)
        print(result)
        subprocess.run(["notify-send", "JARVIS", result[:200]], check=False)


if __name__ == "__main__":
    listen_and_dispatch()
