#!/usr/bin/env bash
# Boost center/front channels for AC Black Flag dialogue on 5.1 soundbar.
# Requires: WINEALSA_CHANNELS=6, winepulse.drv=d, HiFi 5+1 profile.

set -euo pipefail

NORM=65536
BOOST_LR=98304    # 150% front L/R
BOOST_C=131072    # 200% center (dialogue in cutscenes)

sid=$(pactl list sink-inputs 2>/dev/null | awk '
    /^Sink Input #/ { id = $3; gsub("#", "", id); app = "" }
    /application.name = / {
        app = $0
        sub(/.*application.name = "/, "", app)
        sub(/".*/, "", app)
    }
    app == "ACBlackFlag_plus.exe" { print id; exit }
')

[[ -n "$sid" ]] || exit 0

map=$(pactl list sink-inputs 2>/dev/null | awk -v sid="$sid" '
    $0 ~ "^Sink Input #" sid "$" { found = 1 }
    found && /Channel Map:/ {
        sub(/.*Channel Map: /, "")
        print
        exit
    }
')

if [[ "$map" == *"side-left"* ]]; then
    volumes=("$BOOST_LR" "$BOOST_LR" "$BOOST_C" "$NORM" "$NORM" "$NORM" "$NORM" "$NORM")
else
    volumes=("$BOOST_LR" "$BOOST_LR" "$BOOST_C" "$NORM" "$NORM" "$NORM")
fi

pactl set-sink-input-volume "$sid" "${volumes[@]}"