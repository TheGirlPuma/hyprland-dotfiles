-- Vollbild-Spiele: kein Rand, kein Blur, keine Ecken.
-- Vollbild überdeckt Waybar und Dock automatisch.
hl.window_rule({
    name  = "game-fullscreen",
    match = { fullscreen = true },
    border_size = 0,
    rounding    = 0,
    no_blur     = true,
    no_shadow   = true,
})

hl.window_rule({
    name    = "steam-dp1-inset",
    match   = { class = "steam" },
    monitor = "DP-1",
    float   = true,
    size    = { 2540, 1390 },
    move    = { 10, 42 },
    border_size = 0,
    no_blur = true,
})

hl.window_rule({
    name      = "ac-gamescope-borderless",
    match     = { class = "gamescope" },
    monitor   = "DP-1",
    workspace = "1",
    float     = true,
    size      = { 2560, 1440 },
    move      = { 0, 0 },
    border_size = 0,
    rounding    = 0,
    no_blur     = true,
})

hl.window_rule({
    name      = "ac-black-flag-borderless",
    match     = { title = "Assassin's Creed Black Flag Resynced" },
    monitor   = "DP-1",
    workspace = "1",
    float     = true,
    size      = { 2560, 1440 },
    move      = { 0, 1 },
    border_size = 0,
    rounding    = 0,
    no_blur     = true,
})

-- Untapped.gg Companion (läuft im MTGA-Proton-Prefix, Klasse = steam_app_2141910):
-- sonst landen die Fenster als Scroll-Spalten rechts neben MTGA außerhalb des Bildschirms.
-- Eigener Desktop 4 auf dem Dell; "silent", damit der Fokus bei MTGA bleibt.
hl.window_rule({
    name    = "untapped-main",
    match   = { class = "^steam_app_2141910$", title = "^Untapped\\.gg$" },
    monitor = "HDMI-A-1",
    workspace = "4 silent",
    float   = true,
    size    = { "monitor_w*0.6", "monitor_h*0.85" },
    move    = { "monitor_w*0.2", "monitor_h*0.075" },
})

hl.window_rule({
    name    = "untapped-player-deck",
    match   = { class = "^steam_app_2141910$", title = "^Player Deck - Untapped\\.gg$" },
    monitor = "HDMI-A-1",
    workspace = "4 silent",
    float   = true,
    size    = { 340, "monitor_h*0.9" },
    move    = { 10, "monitor_h*0.05" },
})

hl.window_rule({
    name    = "untapped-opponent-deck",
    match   = { class = "^steam_app_2141910$", title = "^Opponent Deck - Untapped\\.gg$" },
    monitor = "HDMI-A-1",
    workspace = "4 silent",
    float   = true,
    size    = { 340, "monitor_h*0.9" },
    move    = { "monitor_w-350", "monitor_h*0.05" },
})

-- Overlay geht unter Wine/Wayland nicht sauber und würde MTGA verdecken → wegparken
hl.window_rule({
    name      = "untapped-overlay-hide",
    match     = { class = "^steam_app_2141910$", title = "^Untapped\\.gg Overlay$" },
    workspace = "special:untapped-overlay silent",
})
