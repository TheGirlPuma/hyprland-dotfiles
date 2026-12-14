# Design: Moderner macOS-Look („Tahoe / Liquid Glass“) in Lila

Stand: 2026-12-14 · vom User freigegeben („ja mach so … aber Lila ist meine Lieblingsfarbe“)

## Absicht
Der bestehende macOS-artige Hyprland-Desktop soll sehr modern wirken, angelehnt an
aktuelles macOS (Tahoe, Liquid Glass). Lila ist die Lieblingsfarbe → Akzentfarbe Lila.
Kein Neubau: vorhandene Teile (Waybar, Quickshell-Dock, Rofi, SDDM-Theme, WhiteSur) werden umgestylt.

## Ziele
- Einheitliche Palette überall: neutrales macOS-Dunkelgrau + Lila-Akzent (macOS systemPurple dunkel `#BF5AF2`)
  statt Tokyo Night. Gilt für Hyprland-Rahmen, Waybar, Dock, Popover, Rofi, Benachrichtigungen, kitty, KDE/Qt, SDDM.
- „Glas“: Menüleiste, Dock, Popover, Benachrichtigungen halbtransparent mit starkem Blur,
  feinem hellem Innenrand (1 px, weiß ~15 %), große Radien.
- Menüleiste transparent (Wallpaper scheint durch), Inhalte schweben.
- Dock: größere Icons, Vergrößerung unter der Maus (Magnification), Punkt unter laufenden Apps.
- Benachrichtigungen + Kontrollzentrum: swaync statt dunst; Glas-Karten oben rechts;
  Kontrollzentrum mit Kacheln (WLAN, Bluetooth, Nicht stören, Lautstärke, Medien).
- Spotlight (Rofi) im Glas-Stil.
- Fenster: Radius ~14, weichere Animationen (Öffnen/Schließen/Workspace) mit macOS-Kurven.
- Login (SDDM tokyo-macos) farblich angeglichen.

## Nicht-Ziele
- Wallpaper bleibt (Wallpaper Engine „Purple Bedroom“, passt zu Lila).
- Keine Apple-Assets (SF Pro, Apple-Wallpaper, Apple-Icons) – Schrift bleibt Inter, Icons WhiteSur.
- Kein Idle/Bildschirmsperre (User-Vorgabe).
- Keine Layout-/Bedienungsänderungen (Keybinds, Scrolling-Layout bleiben).

## Anti-Ziele
- Text darf nicht schlecht lesbar werden (Glas nur für Leisten/Popups, App-Fenster bleiben deckend;
  LibreOffice explizit deckend).
- Keine Performance-Einbußen beim Spielen (Blur nicht auf Vollbild-Spiele; Leisten bei Vollbild weg bleibt).

## Ansätze
1. **Umstylen der bestehenden Teile + swaync** (gewählt): kleinste Änderung, alles bleibt wartbar in den Dotfiles.
2. Alles in Quickshell neu bauen (Leiste, Benachrichtigungen, Kontrollzentrum): einheitlichste Optik,
   aber großer Umbau und Waybar-Workspace-Logik müsste neu entstehen.
3. Fertige Shell (z. B. Caelestia/HyprPanel): schnell, aber fremder Look, Konflikt mit eigenem Dock.
Gewählt 1, weil User Ergebnis will, bestehende Teile schon funktionieren.

## Entscheidungen (Claude, korrigierbar)
- Farbquelle bleibt `hypr/lua/colors.lua` + `waybar/colors.css`; neue Palette „Tahoe Purple“:
  bg `#1C1C1E`, surface `#2C2C2E`, outline `#3A3A3C`, text `#F5F5F7`, sekundär `#98989D`,
  Akzent `#BF5AF2`, Akzent hell `#DA8FFF`, rot `#FF453A`, grün `#30D158`.
  Glas-Hintergrund `rgba(30,30,34,0.45)`.
- Benachrichtigungen: swaync (Repo-Paket) ersetzt dunst; dunst wird deinstalliert.
- Alte Tokyo-Night-Dateien werden ersetzt (git-Tag `pre-tahoe` als Rücksprung).

## Dem Umsetzer überlassen
Exakte Abstände, Animationskurven, Icon-Größen, Magnification-Faktor – nach Augenmaß,
mit `Hyprland --verify-config` und Live-Reload prüfen.
