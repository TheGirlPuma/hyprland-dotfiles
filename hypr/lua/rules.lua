-- --- Dialoge & kleine Tools schweben zentriert ---
hl.window_rule({
    name   = "float-tools",
    match  = { class = "^(org.pulseaudio.pavucontrol|pavucontrol|blueman-manager|nm-connection-editor|nmtui|org.kde.polkit-kde-authentication-agent-1|hyprpolkitagent|xdg-desktop-portal-gtk|org.kde.ark|kvantummanager|qt6ct|nwg-look)$" },
    float  = true,
    center = true,
    size   = { "monitor_w*0.45", "monitor_h*0.55" },
})

hl.window_rule({
    name   = "float-dialogs",
    match  = { title = "^(Open File|Save File|Datei öffnen|Datei speichern|Speichern unter|Öffnen|Select a File|Choose Files|Confirm to replace files|File Operation Progress)(.*)$" },
    float  = true,
    center = true,
})

hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture|Bild-im-Bild)$" },
    float = true,
    pin   = true,
    keep_aspect_ratio = true,
    size  = { "monitor_w*0.25", "monitor_h*0.25" },
    move  = { "monitor_w*0.74", "monitor_h*0.72" },
})

-- Shortcuts-Haftnotiz: schwebend, oben rechts, bleibt bis du schließt
hl.window_rule({
    name  = "shortcuts-sticky",
    match = { class = "shortcuts-sticky" },
    float = true,
    size  = { 440, 780 },
    pin   = true,
})

-- Apps nicht selbst maximieren lassen (sonst füllen sie die Spalte ungefragt)
hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Chat-Apps auf den Nebenmonitor
hl.window_rule({
    name    = "launcher-side-monitor",
    match   = { class = "^(discord|ferdium)$" },
    monitor = "HDMI-A-1",
})

-- --- Blur hinter Leiste, Dock, Launcher, Benachrichtigungen ---
hl.layer_rule({
    name  = "blur-shell",
    match = { namespace = "^(waybar|qs-dock|rofi|notifications|qs-power|qs-audio|qs-network|swaync-control-center|swaync-notification-window)$" },
    blur  = true,
    ignore_alpha = 0.1,
})

hl.layer_rule({
    name    = "no-anim-selection",
    match   = { namespace = "^(selection|hyprpicker)$" },
    no_anim = true,
})
