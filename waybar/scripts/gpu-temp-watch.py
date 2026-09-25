#!/usr/bin/env python3
"""Warn when AMD GPU edge temperature exceeds 85°C."""

from __future__ import annotations

import fcntl
import re
import subprocess
import sys
import time
from pathlib import Path

WARN_TEMP_C = 85
RESET_TEMP_C = 80
POLL_INTERVAL_SEC = 30
LOCK_FILE = Path("/tmp/gpu-temp-watch.lock")


def read_gpu_temp() -> float | None:
    try:
        output = subprocess.check_output(
            ["sensors", "-A", "-u"],
            stderr=subprocess.DEVNULL,
            text=True,
        )
    except (subprocess.CalledProcessError, FileNotFoundError):
        return None

    for line in output.splitlines():
        if ".edge" in line:
            match = re.search(r"([\d.]+)", line.split(":", 1)[-1])
            if match:
                return float(match.group(1))
    return None


def notify(temp: float) -> None:
    subprocess.run(
        [
            "notify-send",
            "-u",
            "critical",
            "🌡️ GPU heiß",
            f"{temp:.0f}°C — Lüfter/Last prüfen",
            "-t",
            "10000",
        ],
        check=False,
    )


def main() -> int:
    lock_fd = LOCK_FILE.open("w")
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return 0

    alerted = False

    while True:
        temp = read_gpu_temp()

        if temp is None:
            alerted = False
        elif temp >= WARN_TEMP_C and not alerted:
            notify(temp)
            alerted = True
        elif temp <= RESET_TEMP_C:
            alerted = False

        time.sleep(POLL_INTERVAL_SEC)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except KeyboardInterrupt:
        raise SystemExit(0)