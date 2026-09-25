#!/bin/bash
# Root helper: AMD GPU dauerhaft auf Maximum (gaming-performance.sh).

set -euo pipefail

for level_file in /sys/class/drm/card*/device/power_dpm_force_performance_level; do
    [[ -f "$level_file" ]] || continue
    echo high >"$level_file"
done