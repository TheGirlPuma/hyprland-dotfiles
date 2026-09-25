#!/usr/bin/env bash
# Schließt Rofi, wenn neben das Fenster geklickt wird (per bindn bei jedem Linksklick).

pgrep -x rofi >/dev/null || exit 0

read -r cx cy < <(hyprctl cursorpos -j | jq -r '"\(.x) \(.y)"')

hyprctl layers -j | jq -e --argjson x "$cx" --argjson y "$cy" '
    [.[] | .levels[] | .[] | select(.namespace == "rofi")
         | select($x >= .x and $x < .x + .w and $y >= .y and $y < .y + .h)]
    | length > 0' >/dev/null || pkill -x rofi
