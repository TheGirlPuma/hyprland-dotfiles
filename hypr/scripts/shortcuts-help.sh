#!/usr/bin/env bash

NOTE_CLASS="shortcuts-sticky"
NOTE_FILE="$HOME/.config/hypr/shortcuts-sticky.txt"
NOTE_W=440
NOTE_H=780
NOTE_Y=40
NOTE_MARGIN=16

# Monitor unter dem Mauszeiger (Waybar-Klick oder Shortcut von dort)
cursor_x=$(hyprctl cursorpos -j | jq '.x')
read -r mon_x mon_w mon_name <<< "$(
    hyprctl monitors -j | jq -r --argjson cx "$cursor_x" '
        .[] | select(.x <= $cx and ($cx < .x + .width)) | "\(.x) \(.width) \(.name)"
    ' | head -1
)"

if [[ -z "$mon_name" ]]; then
    read -r mon_x mon_w mon_name <<< "$(hyprctl monitors -j | jq -r '.[] | select(.focused == true) | "\(.x) \(.width) \(.name)"')"
fi

NOTE_X=$((mon_x + mon_w - NOTE_W - NOTE_MARGIN))

# Erneut öffnen = schließen
pid=$(hyprctl clients -j | jq -r --arg c "$NOTE_CLASS" '.[] | select(.class == $c) | .pid' | head -1)
if [[ -n "$pid" && "$pid" != "null" ]]; then
    kill "$pid" 2>/dev/null
    exit 0
fi

kitty --class "$NOTE_CLASS" \
    --title "Shortcuts" \
    -o initial_window_width="$NOTE_W" \
    -o initial_window_height="$NOTE_H" \
    -o font_size=11 \
    -o window_padding_width=16 \
    -o shell=/bin/sh \
    -o shell_integration=disabled \
    -o hide_window_decorations=no \
    /bin/sh -c "cat '$NOTE_FILE'; exec sleep infinity" &

(
    sleep 0.35
    addr=$(hyprctl clients -j | jq -r --arg c "$NOTE_CLASS" '.[] | select(.class == $c) | .address' | head -1)
    if [[ -n "$addr" && "$addr" != "null" ]]; then
        hyprctl dispatch "hl.dsp.focus({ monitor = \"$mon_name\" })"
        hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
        hyprctl dispatch "hl.dsp.window.move({ x = $NOTE_X, y = $NOTE_Y })"
    fi
) &