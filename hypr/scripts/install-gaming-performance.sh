#!/usr/bin/env bash
# Einmalig ausführen: erlaubt GPU-Optimierung ohne Passwort beim Boot.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GPU_SCRIPT="$(readlink -f "$SCRIPT_DIR/gaming-performance-gpu.sh")"
SUDOERS_FILE="/etc/sudoers.d/gaming-performance"

chmod +x "$SCRIPT_DIR/gaming-performance.sh" "$GPU_SCRIPT"

if ! command -v visudo >/dev/null; then
    echo "Fehler: visudo nicht gefunden."
    exit 1
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

printf '%s ALL=(root) NOPASSWD: %s\n' "$USER" "$GPU_SCRIPT" >"$tmp"
visudo -cf "$tmp"
sudo install -m 440 -o root -g root "$tmp" "$SUDOERS_FILE"

echo "Sudoers-Regel installiert: $SUDOERS_FILE"
echo "Test: ~/.config/hypr/scripts/gaming-performance.sh"