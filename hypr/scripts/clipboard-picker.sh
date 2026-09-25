#!/usr/bin/env bash

theme="${HOME}/.config/rofi/spotlight-dark.rasi"
entry=$(cliphist list | rofi -dmenu -i -p "Zwischenablage" -theme "$theme" -lines 12 -width 40)
[[ -n "$entry" ]] || exit 0

cliphist decode <<<"$entry" | wl-copy
notify-send "📋 Zwischenablage" "Eintrag kopiert" -t 1200