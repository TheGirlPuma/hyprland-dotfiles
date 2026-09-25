#!/usr/bin/env bash
# Dialogue boost + Waybar hide while AC Black Flag is running.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BALANCE="$SCRIPT_DIR/ac-audio-balance.sh"
MARKER=/tmp/ac-audio-watch.pid
BALANCE_INTERVAL=60

if [[ -f "$MARKER" ]]; then
    old_pid=$(cat "$MARKER" 2>/dev/null || true)
    if [[ -n "$old_pid" ]] && kill -0 "$old_pid" 2>/dev/null; then
        exit 0
    fi
fi

(
    layout_done=0
    last_balance=0
    while true; do
        if pactl list sink-inputs 2>/dev/null | grep -q 'application.name = "ACBlackFlag_plus.exe"'; then
            now=$(date +%s)
            if (( now - last_balance >= BALANCE_INTERVAL )); then
                "$BALANCE" 2>/dev/null || true
                last_balance=$now
            fi
            if [[ "$layout_done" -eq 0 ]]; then
                "$SCRIPT_DIR/ac-waybar.sh" hide 2>/dev/null || true
                # gamescope handles sizing; Hyprland fit only without gamescope
                if ! pgrep -x gamescope >/dev/null 2>&1; then
                    sleep 0.2
                    "$SCRIPT_DIR/ac-borderless-fit.sh" 2>/dev/null || true
                fi
                layout_done=1
            fi
        else
            if [[ "$layout_done" -eq 1 ]]; then
                "$SCRIPT_DIR/ac-waybar.sh" show 2>/dev/null || true
            fi
            layout_done=0
            last_balance=0
        fi
        sleep 5
    done
) &

echo $! > "$MARKER"