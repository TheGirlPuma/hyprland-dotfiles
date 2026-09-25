#!/usr/bin/env bash

count=$(hyprctl clients -j 2>/dev/null | jq '[.[] | select(.workspace.name == "special:minimized")] | length')

if (( count > 0 )); then
    printf '{"text":"󰘹 %s","tooltip":"%s minimiert — Klicken zum Anzeigen","class":"active"}\n' "$count" "$count"
else
    printf '{"text":"󰘹","tooltip":"Minimierte Fenster (Super + ↓)","class":"inactive"}\n'
fi