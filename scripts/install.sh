#!/usr/bin/env bash
# Hyprland Dotfiles: Pakete installieren + Symlinks nach ~/.config
# Arch / CachyOS — nach dem Klonen: ./install.sh

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

PACKAGES=(
    # Hyprland
    hyprland hyprlock hyprpaper hyprpolkitagent
    # Leiste, Dock & Launcher
    waybar quickshell rofi
    # Theme-Werkzeuge (Qt/Kvantum, GTK)
    qt6ct kvantum nwg-look inter-font
    # Terminal & Dateien
    kitty dolphin
    # Desktop
    swaync libnotify polkit
    # Clipboard
    wl-clipboard cliphist
    # Audio (Waybar + Media-Keys)
    pipewire pipewire-pulse wireplumber pavucontrol playerctl
    # Netzwerk, Bluetooth (Waybar-Module)
    networkmanager bluez bluez-utils blueman
    # Performance & Monitoring (Gaming-Desktop)
    power-profiles-daemon lm_sensors
    # Screenshots
    grim slurp hyprshot
    # Skripte
    jq
    # Waybar-Icons
    ttf-jetbrains-mono-nerd noto-fonts-emoji
)

# macOS-Theme aus dem AUR (braucht paru oder yay)
AUR_PACKAGES=(
    whitesur-gtk-theme whitesur-icon-theme whitesur-cursor-theme-git
    kvantum-theme-whitesur-git
    linux-wallpaperengine-git
)

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTION]

  (ohne Option)   Pakete installieren + Configs verlinken
  --packages      Nur Pakete installieren
  --config        Nur Symlinks setzen (kein pacman)
  -h, --help      Diese Hilfe

Nach der Installation: hyprctl reload  (oder neu einloggen)
EOF
}

install_packages() {
    if ! command -v pacman >/dev/null 2>&1; then
        echo "Fehler: pacman nicht gefunden — dieses Skript ist für Arch/CachyOS."
        exit 1
    fi

    # Nur fehlende Pakete — installierte werden nicht angefasst (kein Teil-Upgrade).
    # Systemupdate separat: scripts/update-system.sh
    local missing
    mapfile -t missing < <(pacman -T "${PACKAGES[@]}" || true)
    if (( ${#missing[@]} )); then
        echo "=== Fehlende Pakete installieren: ${missing[*]} ==="
        sudo pacman -S --needed "${missing[@]}"
    else
        echo "Alle Repo-Pakete schon installiert."
    fi

    local aur_helper
    aur_helper="$(command -v paru || command -v yay || true)"
    if [[ -n "$aur_helper" ]]; then
        mapfile -t missing < <(pacman -T "${AUR_PACKAGES[@]}" || true)
        if (( ${#missing[@]} )); then
            echo "=== AUR-Pakete installieren: ${missing[*]} ==="
            "$aur_helper" -S --needed "${missing[@]}"
        fi
    else
        echo "Hinweis: paru/yay fehlt — AUR-Pakete manuell installieren: ${AUR_PACKAGES[*]}"
    fi
    echo "Pakete installiert."
}

link_config() {
    local name="$1"
    local target="$REPO/$name"
    local dest="$HOME/.config/$name"

    if [[ -e "$dest" && ! -L "$dest" ]]; then
        mv "$dest" "${dest}.bak.$(date +%s)"
        echo "  Backup: ~/.config/$name"
    elif [[ -L "$dest" ]]; then
        rm -f "$dest"
    fi

    ln -sfn "$target" "$dest"
    echo "  ~/.config/$name -> $target"
}

install_configs() {
    echo "=== Configs verlinken ==="
    mkdir -p "$HOME/.config/rofi/cache"

    link_config hypr
    link_config waybar
    link_config rofi
    link_config swaync
    mkdir -p "$HOME/.config/quickshell"
    ln -sfn "$REPO/quickshell/dock" "$HOME/.config/quickshell/dock"
    echo "  ~/.config/quickshell/dock -> $REPO/quickshell/dock"
    link_config kitty
    mkdir -p "$HOME/.local/share/applications"
    ln -sfn "$REPO/applications/claude-code.desktop" "$HOME/.local/share/applications/claude-code.desktop"
    ln -sfn "$REPO/applications/einstellungen.desktop" "$HOME/.local/share/applications/einstellungen.desktop"

    chmod +x "$REPO/hypr/scripts"/*.sh "$REPO/scripts"/*.sh
    chmod +x "$REPO/waybar/scripts"/*.sh "$REPO/waybar/scripts"/*.py 2>/dev/null || true
    echo "Skripte ausführbar gemacht."

    "$REPO/scripts/apply-theme.sh"

    echo ""
    echo "Hinweis: Login-Bildschirm im gleichen Look (einmalig, braucht sudo):"
    echo "  $REPO/scripts/install-sddm-theme.sh"

    if [[ -x "$REPO/hypr/scripts/install-gaming-performance.sh" ]]; then
        echo ""
        echo "Hinweis: Einmalig für GPU-Max ohne Passwort:"
        echo "  ~/.config/hypr/scripts/install-gaming-performance.sh"
    fi
}

MODE="${1:-all}"

case "$MODE" in
    -h|--help)
        usage
        exit 0
        ;;
    --packages)
        install_packages
        ;;
    --config)
        install_configs
        ;;
    all|"")
        install_packages
        echo ""
        install_configs
        echo ""
        echo "Fertig. Reload: hyprctl reload"
        ;;
    *)
        echo "Unbekannte Option: $MODE"
        usage
        exit 1
        ;;
esac