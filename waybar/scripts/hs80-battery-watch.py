#!/usr/bin/env python3
"""Warn when Corsair HS80 headset battery drops below 10%."""

from __future__ import annotations

import fcntl
import importlib.util
import subprocess
import sys
import time
from pathlib import Path

LOW_THRESHOLD = 10
RESET_THRESHOLD = 12
POLL_INTERVAL_SEC = 60
LOCK_FILE = Path("/tmp/hs80-battery-watch.lock")


def _load_reader():
    module_path = Path(__file__).resolve().parent / "hs80-battery.py"
    spec = importlib.util.spec_from_file_location("hs80_battery", module_path)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Cannot load {module_path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.read_headset_battery


def _notify(level: int) -> None:
    subprocess.run(
        [
            "notify-send",
            "-u",
            "critical",
            "🪫 HS80 Akku fast leer",
            f"Nur noch {level}% – bitte aufladen",
            "-t",
            "12000",
        ],
        check=False,
    )


def main() -> int:
    lock_fd = LOCK_FILE.open("w")
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return 0

    read_headset_battery = _load_reader()
    alerted_low = False

    while True:
        level, charging, _error = read_headset_battery()

        if level is None:
            alerted_low = False
        elif charging is True:
            alerted_low = False
        elif level >= RESET_THRESHOLD:
            alerted_low = False
        elif level < LOW_THRESHOLD and not alerted_low:
            _notify(level)
            alerted_low = True

        time.sleep(POLL_INTERVAL_SEC)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except KeyboardInterrupt:
        raise SystemExit(0)