#!/usr/bin/env bash
# Hintergrund: Wallpaper Engine über linux-wallpaperengine.
# Fehlt das Programm oder der Hintergrund, übernimmt hyprpaper (hyprpaper.conf).

WALLPAPER_ID=2916324703          # Purple Bedroom (Steam-Workshop)
SCREENS=(DP-1 HDMI-A-1)
FPS=30                           # spart GPU; bei Vollbild-Spielen pausiert es ohnehin

STEAM="$HOME/.local/share/Steam/steamapps"
ASSETS="$STEAM/common/wallpaper_engine/assets"

if ! command -v linux-wallpaperengine >/dev/null \
    || [[ ! -d "$STEAM/workshop/content/431960/$WALLPAPER_ID" ]]; then
    pgrep -x hyprpaper >/dev/null || exec hyprpaper -c "$HOME/.config/hypr/hyprpaper.conf"
    exit 0
fi

pkill -x hyprpaper
pkill -x linux-wallpaper

args=()
for screen in "${SCREENS[@]}"; do
    args+=(--screen-root "$screen" --bg "$WALLPAPER_ID" --scaling fill)
done

exec linux-wallpaperengine --silent --fps "$FPS" --assets-dir "$ASSETS" "${args[@]}"
