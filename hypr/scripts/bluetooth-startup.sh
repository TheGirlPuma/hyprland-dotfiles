#!/usr/bin/env bash
# Bluetooth einschalten und vertrauenswürdige Geräte verbinden (Xbox Controller).

rfkill unblock bluetooth 2>/dev/null

for _ in {1..30}; do
    bluetoothctl show 2>/dev/null | grep -q "Powered: yes" && break
    bluetoothctl power on 2>/dev/null
    sleep 0.5
done

bluetoothctl show 2>/dev/null | grep -q "Powered: yes" || exit 0

while read -r _ mac _; do
    [[ -z "$mac" ]] && continue
    info=$(bluetoothctl info "$mac" 2>/dev/null) || continue
    grep -q "Trusted: yes" <<<"$info" || continue
    grep -q "Connected: yes" <<<"$info" && continue
    bluetoothctl connect "$mac" 2>/dev/null &
done < <(bluetoothctl devices 2>/dev/null)