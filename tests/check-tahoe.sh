#!/usr/bin/env bash
# Prüft den Tahoe-Purple-Look. Aufruf: tests/check-tahoe.sh <task-nr|all>
set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"; cd "$REPO"
fail=0
ok()  { echo "  ok   $*"; }
bad() { echo "  FAIL $*"; fail=1; }
has() { grep -qi -- "$2" "$1" && ok "$1 enthält $2" || bad "$1 fehlt $2"; }
not() { grep -qiE -- "$2" "$1" && bad "$1 enthält noch $2" || ok "$1 frei von $2"; }
OLD='1a1b26|24283b|414868|c0caf5|7aa2f7|bb9af7|9aa5ce|565f89'

verify_hypr() {
  local d; d=$(mktemp -d); ln -s "$REPO/hypr" "$d/hypr"
  XDG_CONFIG_HOME=$d Hyprland --verify-config -c "$d/hypr/hyprland.lua" 2>&1 | grep -q "config ok" \
    && ok "Hyprland config ok" || bad "Hyprland verify-config"
  rm -rf "$d"
}

t1() { has hypr/lua/colors.lua bf5af2; not hypr/lua/colors.lua "$OLD"
       grep -qE 'rounding *= *14' hypr/lua/look.lua && ok rounding14 || bad "rounding != 14"
       has hypr/lua/rules.lua swaync; verify_hypr; }
t2() { has waybar/colors.css "#BF5AF2"; not waybar/colors.css "$OLD"; has waybar/style.css "rgba(30, *30, *34"; }
t3() { for f in quickshell/dock/*.qml; do not "$f" "$OLD"; done; has quickshell/dock/shell.qml "#BF5AF2"; }
t4() { has rofi/spotlight-dark.rasi "#BF5AF2"; not rofi/spotlight-dark.rasi "$OLD"; }
t5() { [[ -f swaync/config.json ]] && python3 -c "import json;json.load(open('swaync/config.json'))" && ok "swaync json" || bad "swaync/config.json"
       [[ -f swaync/style.css ]] && has swaync/style.css "#BF5AF2" || bad "swaync/style.css"
       [[ -d dunst ]] && bad "dunst/ existiert noch" || ok "dunst entfernt"
       has hypr/lua/autostart.lua swaync; not scripts/install.sh "link_config dunst"; verify_hypr; }
t6() { has kitty/kitty.conf "#BF5AF2"; not kitty/kitty.conf "$OLD"
       [[ -f kde/TahoePurple.colors && -f qt6ct/colors/TahoePurple.conf ]] && ok "Qt/KDE-Schema" || bad "Qt/KDE-Schema fehlt"
       has scripts/apply-theme.sh TahoePurple; }
t7() { for f in sddm/tokyo-macos/*.qml sddm/tokyo-macos/theme.conf; do not "$f" "$OLD"; done; has sddm/tokyo-macos/Main.qml "#BF5AF2"; }
t8() { local hits; hits=$(grep -rliE "$OLD" --exclude-dir=.git --exclude-dir=docs --exclude-dir=.superpowers --exclude-dir=tests --exclude-dir=conf.d . || true)
       [[ -z "$hits" ]] && ok "keine alten Farben" || bad "alte Farben in: $hits"; verify_hypr; }

# Nachprüfung aus dem Review
tf() { grep -q '"systemsettings"' swaync/config.json && bad "Kachel ruft fehlendes systemsettings" || ok "keine fehlenden Programme in Kacheln"
       for c in $(grep -oP '"command": "\K[a-z0-9-]+' swaync/config.json | sort -u); do [[ $c == sh ]] || command -v "$c" >/dev/null && ok "$c vorhanden" || bad "$c fehlt"; done
       grep -q 'rgba(30, 30, 34, 0.45)' waybar/style.css && bad "Leisten-Glas zu durchsichtig (0.45)" || ok "Leisten-Glas deckender"
       awk '/#workspaces button \{/,/\}/' waybar/style.css | grep -q '@muted' && bad "inaktive Workspaces @muted" || ok "inaktive Workspaces lesbar"; }

case "${1:-all}" in
  fix) echo "Review-Fixes"; tf ;;
  all) for i in 1 2 3 4 5 6 7 8; do echo "Task $i"; t$i; done ;;
  *)   echo "Task $1"; t"$1" ;;
esac
exit $fail
