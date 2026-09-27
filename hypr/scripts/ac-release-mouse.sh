#!/usr/bin/env bash
# Release pointer confinement and move cursor to the side monitor.

set -euo pipefail

hyprctl dispatch "hl.dsp.focus({ window = \"title:Assassin's Creed Black Flag Resynced\" })" 2>/dev/null || true
hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "fullscreen" })' 2>/dev/null || true
hyprctl dispatch 'hl.dsp.cursor.move({ x = -960, y = 900 })'
hyprctl dispatch 'hl.dsp.focus({ monitor = "HDMI-A-1" })'