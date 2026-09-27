hl.config({
    input = {
        kb_layout  = "de",
        kb_variant = "nodeadkeys",
        kb_options = "caps:escape",
        numlock_by_default = true,
        accel_profile = "flat",
        sensitivity = 1.0,
        follow_mouse = 1,
        off_window_axis_events = 2,
    },

    -- Mauszeiger nie automatisch versetzen (wie macOS).
    -- Sonst springt er bei jeder Titeländerung (z. B. Claude Code in Kitty) ins Fenster.
    cursor = {
        no_warps = true,
    },
})
