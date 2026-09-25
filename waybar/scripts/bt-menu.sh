#!/usr/bin/env bash

theme="${HOME}/.config/rofi/spotlight-dark.rasi"
menu=""

while IFS= read -r line; do
    mac=$(awk '{print $2}' <<<"$line")
    name=$(cut -d' ' -f3- <<<"$line")
    battery=""
    if info=$(bluetoothctl info "$mac" 2>/dev/null); then
        battery=$(awk -F': ' '/Battery Percentage/ {gsub(/\.0/,"",$2); print $2"%"}' <<<"$info")
    fi
    if [[ -n "$battery" ]]; then
        menu+="${name} (${battery})\n"
    else
        menu+="${name}\n"
    fi
done < <(bluetoothctl devices Connected 2>/dev/null)

if [[ -z "$menu" ]]; then
    menu="Keine Geräte verbunden\n"
fi

menu+="---\n"
menu+="Blueman öffnen\n"
menu+="Bluetooth-Einstellungen\n"

choice=$(printf '%b' "$menu" | rofi -dmenu -i -p "Bluetooth" -theme "$theme" -lines 8 -width 28)

case "$choice" in
    "Blueman öffnen")
        blueman-manager &
        ;;
    "Bluetooth-Einstellungen")
        blueman-adapters &
        ;;
    ""|*---*)
        ;;
    *)
        mac=$(bluetoothctl devices Connected | rg -F "${choice%% (*}" | awk '{print $2}' | head -1)
        if [[ -n "$mac" ]]; then
            action=$(printf "Info anzeigen\nTrennen\nVertrauen (Auto-Connect)" | rofi -dmenu -i -p "${choice%% (*}" -theme "$theme" -lines 4 -width 24)
            case "$action" in
                "Info anzeigen")
                    notify-send "Bluetooth" "$(bluetoothctl info "$mac" | rg 'Name:|Connected:|Paired:|Battery' | tr '\n' '\n')"
                    ;;
                "Trennen")
                    bluetoothctl disconnect "$mac"
                    notify-send "Bluetooth" "${choice%% (*} getrennt"
                    ;;
                "Vertrauen (Auto-Connect)")
                    bluetoothctl trust "$mac"
                    notify-send "Bluetooth" "${choice%% (*} als vertrauenswürdig gespeichert"
                    ;;
            esac
        fi
        ;;
esac