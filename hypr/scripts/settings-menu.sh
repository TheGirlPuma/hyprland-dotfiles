#!/usr/bin/env bash
# „Einstellungen“ im Dock: kleines Spotlight-Menü zu den Einstellungs-Programmen.
declare -A ITEMS=(
  ["󰏘  Darstellung (GTK, Icons, Schrift)"]="nwg-look"
  ["󰙵  Darstellung (Qt-Apps)"]="qt6ct"
  ["󰕾  Ton"]="pavucontrol"
  ["󰂯  Bluetooth"]="blueman-manager"
  ["󰤨  WLAN"]="qs -c dock ipc call network toggle"
  ["󰂚  Kontrollzentrum"]="swaync-client -t -sw"
)
choice=$(printf '%s\n' "${!ITEMS[@]}" | sort | rofi -dmenu -i -p "Einstellungen" \
  -theme ~/.config/rofi/spotlight-dark.rasi -theme-str 'listview { lines: 6; } entry { placeholder: "Einstellungen"; }')
[[ -n "$choice" && -n "${ITEMS[$choice]:-}" ]] && exec sh -c "${ITEMS[$choice]}"
