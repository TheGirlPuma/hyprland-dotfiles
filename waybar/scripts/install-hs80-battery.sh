#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULE_SRC="${SCRIPT_DIR%/scripts}/udev/99-corsair-hs80-hid.rules"
RULE_DST="/etc/udev/rules.d/100-corsair-hs80-hid.rules"
OLD_RULE="/etc/udev/rules.d/99-corsair-hs80-hid.rules"

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "Dieses Skript benötigt root-Rechte für die udev-Regel."
    echo "Bitte ausführen: sudo $0"
    exit 1
fi

if [[ ! -f "$RULE_SRC" ]]; then
    echo "Regeldatei fehlt: $RULE_SRC"
    exit 1
fi

if [[ -f "$OLD_RULE" ]]; then
    rm -f "$OLD_RULE"
    echo "Alte Regel entfernt: $OLD_RULE"
fi

install -Dm644 "$RULE_SRC" "$RULE_DST"
udevadm control --reload-rules
udevadm trigger --subsystem-match=hidraw --action=add

TARGET_USER="${SUDO_USER:-${USER}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

echo "udev-Regel installiert: $RULE_DST"
echo "HID-Zugriff für Gruppe 'audio' freigeschaltet."
echo "Waybar neu laden: ${TARGET_HOME}/.config/hypr/scripts/start-waybar.sh"