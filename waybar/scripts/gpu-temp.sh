#!/usr/bin/env bash
# Waybar: AMD GPU edge temperature.

temp=$(sensors -A 2>/dev/null | awk '/edge:/{gsub(/\+|°C/,"",$2); print $2; exit}')
if [[ -z "$temp" ]]; then
    echo '{"text":"","tooltip":"GPU-Temp nicht verfügbar","class":"unavailable"}'
    exit 0
fi

pct=${temp%.*}
class="cool"
if (( pct >= 85 )); then
    class="hot"
elif (( pct >= 70 )); then
    class="warm"
fi

    printf '{"text":" %s°","tooltip":"GPU: %s°C","class":"%s"}\n' "$pct" "$temp" "$class"