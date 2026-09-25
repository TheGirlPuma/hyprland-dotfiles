#!/usr/bin/env bash
# Hide/show Waybar while AC Black Flag is running.

set -euo pipefail

MARKER=/tmp/ac-waybar-hidden
START="$HOME/.config/hypr/scripts/start-waybar.sh"

hide() {
    pgrep -x waybar >/dev/null || return 0
    pkill -x waybar 2>/dev/null || true
    for _ in {1..30}; do
        pgrep -x waybar >/dev/null || break
        sleep 0.05
    done
    touch "$MARKER"
}

show() {
    [[ -f "$MARKER" ]] || return 0
    rm -f "$MARKER"
    [[ -x "$START" ]] && "$START" &
}

case "${1:-}" in
    hide) hide ;;
    show) show ;;
    *)
        echo "Usage: $0 hide|show" >&2
        exit 1
        ;;
esac