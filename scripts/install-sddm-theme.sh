#!/usr/bin/env bash
# Login-Bildschirm (SDDM) im Desktop-Look: kopiert sddm/tokyo-macos nach
# /usr/share/sddm/themes und aktiviert es. Braucht sudo (SDDM liest nicht aus ~).
# Test ohne Abmelden: sddm-greeter-qt6 --test-mode --theme sddm/tokyo-macos

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME=tokyo-macos

sudo install -d "/usr/share/sddm/themes/$THEME"
sudo cp -r "$REPO/sddm/$THEME/." "/usr/share/sddm/themes/$THEME/"

sudo install -d /etc/sddm.conf.d
sudo tee /etc/sddm.conf.d/10-theme.conf >/dev/null <<CONF
[Theme]
Current=$THEME
CursorTheme=WhiteSur-cursors
Font=Inter
CONF

# Monitore im Login genauso anordnen wie in Hyprland (sonst sind sie vertauscht)
sudo install -Dm755 "$REPO/sddm/Xsetup-monitors" /etc/sddm/Xsetup-monitors
sudo tee /etc/sddm.conf.d/20-monitors.conf >/dev/null <<CONF
[X11]
DisplayCommand=/etc/sddm/Xsetup-monitors
CONF

echo "SDDM-Theme '$THEME' aktiv — sichtbar beim nächsten Abmelden/Neustart."
