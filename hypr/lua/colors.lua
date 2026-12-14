-- Tahoe Purple — einzige Farbquelle für Hyprland (macOS-Dunkelgrau + Lila).
-- Gleiche Werte: waybar/colors.css, rofi/spotlight-dark.rasi, swaync/style.css,
-- quickshell/dock/shell.qml, kitty/kitty.conf, sddm/tokyo-macos

return {
    bg          = "rgb(1c1c1e)",
    surface     = "rgb(2c2c2e)",
    outline     = "rgb(3a3a3c)",
    text        = "rgb(f5f5f7)",
    subtext     = "rgb(98989d)",
    accent      = "rgb(bf5af2)",
    accentLight = "rgb(da8fff)",
    red         = "rgb(ff453a)",
    green       = "rgb(30d158)",

    -- Rahmen: dünn und dezent wie bei macOS, aktives Fenster mit Lila-Hauch
    borderActive   = "rgba(bf5af266)",
    borderInactive = "rgba(ffffff14)",
}
