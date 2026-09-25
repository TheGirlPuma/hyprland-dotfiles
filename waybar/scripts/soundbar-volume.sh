#!/usr/bin/env bash
# Waybar-Modul: immer Soundbar 5.1 Speakers — unabhängig vom Standard-Ausgabegerät.
# Effektive Lautstärke = PipeWire × ALSA-Hardware.

ALSA_CARD="Audio"
STEP=5
MAX_VOL="1.53"   # 153 % — dein üblicher Boost-Endwert

soundbar_sink() {
    wpctl status 2>/dev/null | awk '
        /Sinks:/ { in_sinks=1; next }
        in_sinks && /Sources:/ { exit }
        in_sinks && /Soundbar 5\.1 Speakers/ {
            for (i = 1; i <= NF; i++)
                if ($i ~ /^[0-9]+\.$/) { gsub(/\./, "", $i); print $i; exit }
        }
    '
}

alsa_hw_pct() {
    amixer -c "$ALSA_CARD" sget PCM,0 2>/dev/null | awk -F'[][]' '
        /: Playback [0-9]+ \[/ { gsub(/%/, "", $2); print $2; exit }
    '
}

effective_pct() {
    local sink raw pw_vol alsa_pct max_pct
    sink=$(soundbar_sink)
    [[ -z "$sink" ]] && return 1
    raw=$(wpctl get-volume "$sink" 2>/dev/null) || return 1
    if grep -q MUTED <<<"$raw"; then
        echo "muted"
        return 0
    fi
    pw_vol=$(awk '{print $2}' <<<"$raw")
    alsa_pct=$(alsa_hw_pct)
    [[ -z "$alsa_pct" ]] && alsa_pct=100
    max_pct=$(awk -v m="$MAX_VOL" 'BEGIN { printf "%d", m * 100 }')
    awk -v p="$pw_vol" -v a="$alsa_pct" -v cap="$max_pct" \
        'BEGIN { v = p * a; if (v > cap) v = cap; printf "%d", v }'
}

set_effective_pct() {
    local sink target=$1
    sink=$(soundbar_sink)
    [[ -z "$sink" ]] && return 1
    amixer -c "$ALSA_CARD" sset PCM,0 100% unmute &>/dev/null
    wpctl set-volume --limit "$MAX_VOL" "$sink" "${target}%"
}

normalize_hw_preserve_level() {
    local sink alsa_pct eff
    sink=$(soundbar_sink)
    [[ -z "$sink" ]] && return 1
    alsa_pct=$(alsa_hw_pct)
    [[ -z "$alsa_pct" || "$alsa_pct" -eq 100 ]] && return 0
    eff=$(effective_pct)
    [[ "$eff" == "muted" ]] && return 0
    amixer -c "$ALSA_CARD" sset PCM,0 100% unmute &>/dev/null
    wpctl set-volume --limit "$MAX_VOL" "$sink" "${eff}%"
}

case "$1" in
    vol-up)
        sink=$(soundbar_sink)
        max_pct=$(awk -v m="$MAX_VOL" 'BEGIN { printf "%d", m * 100 }')
        eff=$(effective_pct)
        [[ "$eff" == "muted" ]] && wpctl set-mute "$sink" 0
        eff=$(effective_pct)
        new=$(( eff + STEP ))
        (( new > max_pct )) && new=$max_pct
        set_effective_pct "$new"
        notify-send "♪ ▲ Soundbar" "${new}%" -t 700
        ;;
    vol-down)
        sink=$(soundbar_sink)
        eff=$(effective_pct)
        [[ "$eff" == "muted" ]] && wpctl set-mute "$sink" 0
        eff=$(effective_pct)
        new=$(( eff - STEP ))
        (( new < 0 )) && new=0
        set_effective_pct "$new"
        notify-send "♪ ▼ Soundbar" "${new}%" -t 700
        ;;
    mute)
        sink=$(soundbar_sink)
        [[ -n "$sink" ]] && wpctl set-mute "$sink" toggle
        notify-send "🔇 Soundbar" -t 800
        ;;
    sync)
        normalize_hw_preserve_level
        ;;
    *)
        vol=$(effective_pct) || exit 0
        if [[ "$vol" == "muted" ]]; then
            printf '%s\n' '{"text":"󰝟","tooltip":"Soundbar 5.1 · stumm","class":"muted"}'
            exit 0
        fi
        icon="󰕾"
        (( vol < 30 )) && icon="󰕿"
        (( vol < 70 )) && icon="󰖀"
        printf '%s\n' "{\"text\":\"${icon} ${vol}%\",\"tooltip\":\"Soundbar 5.1 · ${vol}%\",\"class\":\"sound\"}"
        ;;
esac