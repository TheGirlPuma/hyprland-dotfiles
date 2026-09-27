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
