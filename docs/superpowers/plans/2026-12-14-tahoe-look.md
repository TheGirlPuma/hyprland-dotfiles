# Tahoe-Look in Lila — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bestehenden Hyprland-Desktop auf aktuellen macOS-Look (Liquid Glass) mit Lila-Akzent umstylen.

**Architecture:** Nur Umstylen vorhandener Teile in `~/hyprland-dotfiles` (live per Symlink nach `~/.config`). Neue Palette „Tahoe Purple“ ersetzt Tokyo Night in jeder Farbquelle; dunst wird durch swaync ersetzt. Kein Code mit Logik → „Tests“ sind Prüfbefehle (Config-Validierung, Laden ohne Fehler, Grep auf alte Farben) plus Sichtkontrolle per Screenshot (`grim`).

**Tech Stack:** Hyprland (Lua-Config), Waybar (GTK-CSS), Quickshell (QML), Rofi (rasi), swaync (CSS/JSON), kitty, KDE/qt6ct-Farbschemata, SDDM (Qt6 QML).

**Spec:** `docs/superpowers/specs/2026-12-14-tahoe-look-design.md`

## Global Constraints

- Palette (exakt): bg `#1C1C1E`, surface `#2C2C2E`, outline `#3A3A3C`, text `#F5F5F7`, sekundär `#98989D`, Akzent `#BF5AF2`, Akzent hell `#DA8FFF`, rot `#FF453A`, grün `#30D158`; Glas-Hintergrund `rgba(30,30,34,0.45)`; Glas-Rand 1 px weiß ~15 %.
- Schrift Inter; Icons/Cursor WhiteSur; Wallpaper unverändert (`hypr/scripts/wallpaper.sh`).
- App-Fenster bleiben deckend (`active_opacity`/`inactive_opacity` = 1.0); LibreOffice keine Opacity.
- Kein hypridle/Idle hinzufügen.
- Hyprland-Prüfung: `D=$(mktemp -d); ln -s ~/hyprland-dotfiles/hypr $D/hypr; XDG_CONFIG_HOME=$D Hyprland --verify-config -c $D/hypr/hyprland.lua` → `config ok`.
- Rücksprung: git-Tag `pre-tahoe`.
- sudo-Schritte (Pakete, SDDM-Installation) führt der User aus; Plan nennt den Befehl.

## Review Focus

1. Lesbarkeit auf hellem Wallpaper-Bereich: Text in Glas-Leisten muss lesbar bleiben → Leisten-Text `#F5F5F7` mit leichtem Schatten/Kontrast; Sichtkontrolle per Screenshot in Task 2.
2. Zwei Monitore unterschiedlicher Größe: Dock/Leiste auf DP-1 und HDMI-A-1 gleich korrekt → Screenshot beider Ausgänge in Task 2/3.
3. Vollbild/Spiele: Leisten verschwinden weiter, kein Blur-Overhead → Task 1 prüft, dass bestehende Fullscreen-Regeln unverändert sind.
4. Benachrichtigungen während dunst noch installiert ist: D-Bus-Konflikt → Task 5 startet swaync explizit im Autostart, und User deinstalliert dunst.
5. Alte Farben vergessen: irgendwo bleibt Tokyo-Blau → Task 8 grept das ganze Repo nach alten Hexwerten.

---

### Task 1: Palette + Hyprland-Fenster

**Files:** Modify `hypr/lua/colors.lua`, `hypr/lua/look.lua`, `hypr/lua/rules.lua`

**Interfaces:** Produces Farbnamen in `colors.lua`: `bg, surface, outline, text, subtext, accent, accentLight, red, green, borderActive, borderInactive` (bestehende Keys `blue`/`purple` bleiben als Alias auf `accent`, falls woanders genutzt — vorher `grep -rn "c\.blue\|c\.purple" hypr/`).

- [ ] Step 1: `colors.lua` auf Palette umstellen; `borderActive = "rgba(bf5af266)"`, `borderInactive = "rgba(ffffff14)"`; Kommentar „Tahoe Purple“.
- [ ] Step 2: `look.lua`: `rounding = 14`, Blur `size = 12, passes = 3, vibrancy = 0.25`, Shadow `range = 32`.
- [ ] Step 3: `rules.lua`: Layer-Regel um `swaync-control-center|swaync-notification-window` ergänzen (Blur + `ignore_alpha 0.1`).
- [ ] Step 4: Prüfen → `config ok`; dann `hyprctl reload` und `hyprctl configerrors` → leer.
- [ ] Step 5: Commit `look: Tahoe-Purple-Palette, rundere Fenster, stärkerer Blur`.

### Task 2: Waybar als Glas-Menüleiste

**Files:** Modify `waybar/colors.css`, `waybar/style.css`

- [ ] Step 1: `colors.css` auf Palette (gleiche Namen wie bisher behalten, `blue`/`purple` → Akzent), plus `@define-color accent #BF5AF2; @define-color accent_light #DA8FFF;`.
- [ ] Step 2: `style.css`: `window#waybar` transparent (`background: alpha(@bg, 0.0)`); Module-Pillen `background: rgba(30,30,34,0.45); border: 1px solid alpha(white,0.15); border-radius: 12px`; aktiver Workspace Akzent-Hintergrund; Text `@text` mit `text-shadow: 0 1px 2px alpha(black,0.4)`.
- [ ] Step 3: `pkill -SIGUSR2 waybar` (Reload); `journalctl --user -n 20 | grep -i waybar` ohne CSS-Fehler.
- [ ] Step 4: Screenshot `grim -o DP-1 /tmp/…/bar-dp1.png` und `-o HDMI-A-1` → Sichtkontrolle Lesbarkeit.
- [ ] Step 5: Commit `waybar: Glas-Menüleiste in Tahoe Purple`.

### Task 3: Dock + Popover (Quickshell)

**Files:** Modify `quickshell/dock/shell.qml`, `Popover.qml`, `MenuRow.qml`, `DockItem.qml`, `AudioMenu.qml`, `NetworkMenu.qml`, `PowerMenu.qml`

- [ ] Step 1: In `shell.qml` Farbproperties zentral: `bgColor = Qt.rgba(30/255,30/255,34/255,0.45)`, `borderColor = Qt.rgba(1,1,1,0.15)`, `textColor = "#F5F5F7"`, `accent = "#BF5AF2"`; `iconSize: 52`; Dock-Radius 24.
- [ ] Step 2: Alle 23 hart codierten Hexfarben in den QML-Dateien auf diese Properties bzw. Palette umstellen (`grep -n "#[0-9a-fA-F]\{6\}" quickshell/dock/*.qml` danach nur noch Palettenwerte).
- [ ] Step 3: Laufende-App-Punkt in `DockItem.qml` in Akzentfarbe, 5 px.
- [ ] Step 4: `pkill -x qs; qs -c dock -d` und `qs log -c dock` ohne QML-Fehler; Screenshot beider Monitore inkl. Hover-Vergrößerung und geöffnetem WLAN-Popover.
- [ ] Step 5: Commit `dock: Liquid-Glass-Optik, Lila-Akzent`.

### Task 4: Spotlight (Rofi)

**Files:** Modify `rofi/spotlight-dark.rasi`

- [ ] Step 1: Fenster `background-color: rgba(30,30,34,0.55)`, `border: 1px; border-color: rgba(255,255,255,0.15); border-radius: 18px`; Auswahl `#BF5AF2` mit Text `#F5F5F7`.
- [ ] Step 2: `rofi -show drun -theme ~/.config/rofi/spotlight-dark.rasi` öffnet ohne Parser-Fehler; Screenshot.
- [ ] Step 3: Commit `rofi: Spotlight im Glas-Stil`.

### Task 5: swaync ersetzt dunst

**Files:** Create `swaync/config.json`, `swaync/style.css`; Modify `hypr/lua/autostart.lua`, `hypr/lua/binds.lua`, `scripts/install.sh`, `waybar/config` (bzw. `modules.jsonc`); Delete `dunst/`

**Interfaces:** Produces Layer-Namespaces `swaync-control-center`, `swaync-notification-window` (in Task 1 schon geblurt); Befehl `swaync-client -t -sw` öffnet Kontrollzentrum.

- [ ] Step 1: User installiert: `sudo pacman -S swaync && sudo pacman -Rns dunst`.
- [ ] Step 2: `config.json`: Position oben rechts, `widgets: ["title","dnd","volume","mpris","buttons-grid","notifications"]`, `buttons-grid` mit WLAN (`nm-connection-editor`) und Bluetooth (`blueman-manager`).
- [ ] Step 3: `style.css`: Glas-Karten (Palette, Radius 16, Rand weiß 15 %), Akzent für Schalter/Slider.
- [ ] Step 4: `autostart.lua`: `hl.exec_cmd("swaync")`; `binds.lua`: `mod("N")` → `swaync-client -t -sw` (vorher prüfen, dass `mod("N")` frei ist); Waybar-Modul `custom/notification` (swaync-client `-swb` JSON) ganz rechts, Klick öffnet Kontrollzentrum.
- [ ] Step 5: `install.sh`: `dunst` → `swaync` in Paketliste; `link_config dunst` → `link_config swaync`; Symlink `~/.config/swaync` anlegen.
- [ ] Step 6: `swaync & notify-send "Test" "Hallo"` → Karte erscheint oben rechts; `swaync-client -t` öffnet Kontrollzentrum; Screenshot.
- [ ] Step 7: Hyprland-Prüfung `config ok`; Commit `swaync statt dunst: Glas-Benachrichtigungen + Kontrollzentrum`.

### Task 6: Terminal + Qt/KDE-Farben

**Files:** Modify `kitty/kitty.conf`; Create `kde/TahoePurple.colors`, `qt6ct/colors/TahoePurple.conf`; Modify `scripts/apply-theme.sh`; Delete `kde/TokyoNight.colors`, `qt6ct/colors/TokyoNight.conf`

- [ ] Step 1: kitty: Vorder-/Hintergrund/Selektion/Cursor auf Palette (`selection_background #BF5AF2` 40 %-Mischung `#5A3470`), 16 ANSI-Farben macOS-Terminal-ähnlich mit Lila als Magenta; `background_opacity 0.85` bleibt.
- [ ] Step 2: KDE- und qt6ct-Schema aus den TokyoNight-Dateien kopieren, Werte auf Palette ersetzen; `apply-theme.sh` auf neue Namen (inkl. `dolphinrc` ColorScheme).
- [ ] Step 3: `scripts/apply-theme.sh` ausführen; kitty neu öffnen, Dolphin öffnen → dunkle Schrift nirgends auf dunklem Grund; Screenshot.
- [ ] Step 4: Commit `kitty/Qt/KDE: Tahoe-Purple-Farben`.

### Task 7: Login-Bildschirm

**Files:** Modify `sddm/tokyo-macos/Main.qml`, `sddm/tokyo-macos/theme.conf`, `sddm/tokyo-macos/PowerButton.qml`

- [ ] Step 1: Farben in den drei Dateien auf Palette; Login-Feld als Glas-Pille (weiß 15 %-Rand, Radius 20), Akzent `#BF5AF2`.
- [ ] Step 2: Hintergrund `background.jpg` durch ein Standbild des Wallpapers „Purple Bedroom“ ersetzen (aus Workshop-Ordner `preview.*` bzw. ein Frame), damit Login und Desktop zusammenpassen.
- [ ] Step 3: `sddm-greeter-qt6 --test-mode --theme sddm/tokyo-macos` → öffnet ohne QML-Fehler; Screenshot.
- [ ] Step 4: Commit `sddm: Login in Tahoe Purple`; User führt `scripts/install-sddm-theme.sh` aus.

### Task 8: Aufräumen + Gesamtkontrolle

**Files:** Modify Kommentare in `hypr/lua/colors.lua`, `waybar/colors.css` (Verweise auf nwg-dock/dunst entfernen)

- [ ] Step 1: `grep -rniE "1a1b26|24283b|414868|c0caf5|7aa2f7|bb9af7|9aa5ce|565f89|tokyo" --exclude-dir=.git --exclude-dir=docs .` → nur noch Treffer im SDDM-Ordnernamen `tokyo-macos`/Installskript.
- [ ] Step 2: Hyprland-Prüfung `config ok`; Screenshots beider Monitore (Desktop leer, mit Fenstern, mit Kontrollzentrum offen).
- [ ] Step 3: Commit `chore: Tokyo-Night-Reste entfernt`; Memory-Datei aktualisieren (Palette Tahoe Purple, swaync).
