#!/usr/bin/env bash

theme="${HOME}/.config/rofi/spotlight-dark.rasi"
declare -A sinks=()
menu=""

in_sinks=0
while IFS= read -r line; do
    [[ "$line" == *"Sinks:"* ]] && in_sinks=1 && continue
    [[ "$line" == *"Sources:"* ]] && break
    [[ $in_sinks -eq 1 ]] || continue

    if [[ "$line" =~ \*[[:space:]]*([0-9]+)\.[[:space:]](.+)[[:space:]]\[vol: ]]; then
        sinks["* ${BASH_REMATCH[2]}"]="${BASH_REMATCH[1]}"
    elif [[ "$line" =~ ^[[:space:]]+([0-9]+)\.[[:space:]](.+)[[:space:]]\[vol: ]]; then
        sinks["${BASH_REMATCH[2]}"]="${BASH_REMATCH[1]}"
    fi
done < <(wpctl status 2>/dev/null)

if [[ ${#sinks[@]} -eq 0 ]]; then
    notify-send "🔊 Audio" "Keine Ausgabegeräte gefunden" -t 3000
    exit 0
fi

while IFS= read -r name; do
    menu+="${name}"$'\n'
done < <(printf '%s\n' "${!sinks[@]}" | sort)

choice=$(printf '%s' "$menu" | rofi -dmenu -i -p "Audio-Ausgang" -theme "$theme" -lines 8 -width 34)
[[ -n "$choice" ]] || exit 0

id="${sinks[$choice]}"
[[ -n "$id" ]] || exit 0

wpctl set-default "$id"
label="${choice#\* }"
notify-send "🔊 Audio" "$label" -t 2500