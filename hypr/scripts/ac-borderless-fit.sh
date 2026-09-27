#!/usr/bin/env bash
# Fit AC Black Flag borderless to full DP-1 (2560x1440 @ 0,1), no Hyprland pointer lock.

set -euo pipefail

TITLE="Assassin's Creed Black Flag Resynced"
MON_X=0
MON_Y=1   # 1px offset prevents Hyprland pointer-lock fullscreen
MON_W=2560
MON_H=1440

addr=$(hyprctl clients -j | python3 -c '
import sys, json
title = sys.argv[1]
for c in json.load(sys.stdin):
    if c.get("title") == title:
        print(c["address"])
        break
' "$TITLE")

[[ -n "$addr" ]] || exit 0

floating=$(hyprctl clients -j | python3 -c '
import sys, json
addr = sys.argv[1]
for c in json.load(sys.stdin):
    if c.get("address") == addr:
        print("true" if c.get("floating") else "false")
        break
' "$addr")

win="address:$addr"
hyprctl dispatch "hl.dsp.focus({ window = \"$win\" })"
if [[ "$floating" != "true" ]]; then
    hyprctl dispatch 'hl.dsp.window.float({ action = "enable" })'
fi
hyprctl dispatch "hl.dsp.window.fullscreen_state({ window = \"$win\", internal = 0, client = 0 })"
hyprctl dispatch "hl.dsp.window.fullscreen({ window = \"$win\", action = \"unset\" })"
hyprctl dispatch "hl.dsp.window.move({ window = \"$win\", monitor = \"DP-1\" })"
hyprctl dispatch "hl.dsp.window.resize({ window = \"$win\", x = $MON_W, y = $MON_H })"
hyprctl dispatch "hl.dsp.window.move({ window = \"$win\", x = $MON_X, y = $MON_Y })"