#!/usr/bin/env bash

for _ in {1..40}; do
    wpctl get-volume @DEFAULT_SINK@ &>/dev/null && break
    sleep 0.25
done

soundbar_id=$(wpctl status 2>/dev/null | awk '
    /Sinks:/ { in_sinks=1; next }
    in_sinks && /Sources:/ { exit }
    in_sinks && /Soundbar 5\.1 Speakers/ {
        for (i = 1; i <= NF; i++)
            if ($i ~ /^[0-9]+\.$/) { gsub(/\./, "", $i); print $i; exit }
    }
')
if [[ -n "$soundbar_id" ]]; then
    wpctl set-default "$soundbar_id" 2>/dev/null
    ~/.config/waybar/scripts/soundbar-volume.sh sync
fi

vol=$(wpctl get-volume @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
[[ -n "$vol" ]] || exit 0

pct=$(awk -v v="$vol" 'BEGIN { printf "%.0f", v * 100 }')
sink=$(wpctl status 2>/dev/null | awk '/\*.*\[vol:/{sub(/^.*\* +[0-9]+\. /,""); sub(/ +\[vol:.*/,""); print; exit}')

notify-send "🔊 Lautstärke" "Startpegel: ${pct}%\n${sink}" -t 6000