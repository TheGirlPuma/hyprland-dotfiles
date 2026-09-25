#!/usr/bin/env bash
# Gaming-Desktop: CPU + GPU auf volle Leistung (Autostart).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
changed=0

if command -v powerprofilesctl >/dev/null 2>&1; then
    current=$(powerprofilesctl get 2>/dev/null || true)
    if [[ "$current" != "performance" ]]; then
        powerprofilesctl set performance
        changed=1
    fi
fi

if [[ -x "$SCRIPT_DIR/gaming-performance-gpu.sh" ]]; then
    if sudo -n "$SCRIPT_DIR/gaming-performance-gpu.sh" 2>/dev/null; then
        changed=1
    fi
fi

if [[ "$changed" -eq 1 ]]; then
    notify-send "⚡ Performance" "CPU-Profil: performance\nGPU: high" -t 4000
fi