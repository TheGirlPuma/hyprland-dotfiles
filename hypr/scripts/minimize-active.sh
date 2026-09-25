#!/usr/bin/env bash
# Aktives Fenster minimieren (Special Workspace, Windows-ähnlich).

addr=$(hyprctl activewindow -j 2>/dev/null | jq -r '.address // empty')
[[ -n "$addr" ]] || exit 0

if [[ "$(hyprctl activewindow -j | jq -r '.workspace.name')" == "special:minimized" ]]; then
    hyprctl dispatch togglespecialworkspace minimized
else
    hyprctl dispatch movetoworkspacesilent special:minimized
fi