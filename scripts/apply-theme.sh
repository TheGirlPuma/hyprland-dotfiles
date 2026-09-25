#!/usr/bin/env bash
# WhiteSur (GTK, Icons, Cursor, Kvantum) + Inter setzen.
# Fehlt ein Theme, bleibt der bisherige Wert — einfach nach der Installation erneut ausführen.

set -u

has_theme() { [[ -d "/usr/share/$1/$2" || -d "$HOME/.local/share/$1/$2" || -d "$HOME/.$1/$2" ]]; }

set_gs() { gsettings set org.gnome.desktop.interface "$1" "$2" && echo "  $1 = $2"; }

echo "=== Theme anwenden ==="
set_gs color-scheme "prefer-dark"
set_gs font-name "Inter 10"
has_theme themes WhiteSur-Dark     && set_gs gtk-theme "WhiteSur-Dark"
has_theme icons  WhiteSur-dark     && set_gs icon-theme "WhiteSur-dark"
has_theme icons  WhiteSur-cursors  && set_gs cursor-theme "WhiteSur-cursors"

# Qt-Apps (Dolphin & Co.) über Kvantum
if command -v kvantummanager >/dev/null && [[ -d /usr/share/Kvantum/WhiteSur ]]; then
    kvantummanager --set WhiteSurDark >/dev/null && echo "  Kvantum = WhiteSurDark"
    conf="$HOME/.config/qt6ct/qt6ct.conf"
    if [[ ! -f "$conf" ]]; then
        mkdir -p "$(dirname "$conf")"
        printf '[Appearance]\nstyle=kvantum\nicon_theme=WhiteSur-dark\n' > "$conf"
        echo "  qt6ct: Stil kvantum"
    fi
fi
