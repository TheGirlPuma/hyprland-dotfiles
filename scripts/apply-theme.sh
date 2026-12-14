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
    mkdir -p "$(dirname "$conf")"
    printf '[Appearance]\nstyle=kvantum\nicon_theme=WhiteSur-dark\ncustom_palette=true\ncolor_scheme_path=%s\n' \
        "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/qt6ct/colors/TahoePurple.conf" > "$conf"
    echo "  qt6ct: Stil kvantum, Palette Tahoe Purple"
fi

# KDE-Apps (Dolphin, Ark …) lesen ihre Farben aus kdeglobals — sonst Breeze hell = dunkle Schrift
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$HOME/.local/share/color-schemes"
ln -sfn "$REPO/kde/TahoePurple.colors" "$HOME/.local/share/color-schemes/TahoePurple.colors"
if [[ ! -e "$HOME/.config/kdeglobals" ]] || grep -qE '^ColorScheme=(TokyoNight|TahoePurple)' "$HOME/.config/kdeglobals"; then
    cp "$REPO/kde/TahoePurple.colors" "$HOME/.config/kdeglobals"
    echo "  KDE-Farbschema = Tahoe Purple"
fi
# Dolphin setzt außerhalb von Plasma sonst Breeze hell
command -v kwriteconfig6 >/dev/null && kwriteconfig6 --file dolphinrc --group UiSettings --key ColorScheme TahoePurple
