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

hyprctl dispatch focuswindow "address:$addr"
if [[ "$floating" != "true" ]]; then
    hyprctl dispatch setfloating
fi
hyprctl dispatch fullscreenstate global 0,"address:$addr"
hyprctl dispatch fullscreen 0,"address:$addr"
hyprctl dispatch movewindow mon:DP-1
hyprctl dispatch resizewindowpixel exact "$MON_W" "$MON_H","address:$addr"
hyprctl dispatch movewindowpixel exact "$MON_X" "$MON_Y","address:$addr"