#!/bin/bash
# Nur PipeWire — kein paralleles amixer (verhindert desync + Waybar-Sprünge).

case "$1" in
    vol-up|vol-down)
        if wpctl status 2>/dev/null | grep -q '\*.*Soundbar 5\.1 Speakers'; then
            exec ~/.config/waybar/scripts/soundbar-volume.sh "$1"
        fi
        if [[ "$1" == vol-up ]]; then
            wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 5%+
            notify-send "♪ ▲" "+5%" -t 700
        else
            wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
            notify-send "♪ ▼" "-5%" -t 700
        fi
        ;;
    mute)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        notify-send "🔇 Mute" -t 800
        ;;
    play-pause)
        playerctl play-pause
        notify-send "⏯" "Play / Pause" -t 600
        ;;
    next)
        playerctl next
        notify-send "⏭" "Nächster Titel" -t 600
        ;;
    prev)
        playerctl previous
        notify-send "⏮" "Vorheriger Titel" -t 600
        ;;
    stop)
        playerctl stop
        notify-send "⏹" "Gestoppt" -t 600
        ;;
esac