#!/usr/bin/env bash
# Release pointer confinement and move cursor to the side monitor.

set -euo pipefail

hyprctl dispatch focuswindow "title:Assassin's Creed Black Flag Resynced" 2>/dev/null || true
hyprctl dispatch fullscreen 0 2>/dev/null || true
hyprctl dispatch movecursor -960 900
hyprctl dispatch focusmonitor HDMI-A-1