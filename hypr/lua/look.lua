-- macOS-Look: wenig Rand, runde Ecken, weiche Schatten, Blur

local c = require("lua.colors")

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 1,
        col = {
            active_border   = c.borderActive,
            inactive_border = c.borderInactive,
        },

        -- Größe am Fensterrand ziehen wie unter Windows
        resize_on_border = true,
        extend_border_grab_area = 12,
        hover_icon_on_border = true,

        -- Schwebende Fenster rasten an Rändern und anderen Fenstern ein
        snap = {
            enabled = true,
            window_gap = 8,
            monitor_gap = 12,
            respect_gaps = true,
        },
    },

    decoration = {
        rounding = 14,
        rounding_power = 2.4,

        active_opacity = 1.0,
        inactive_opacity = 1.0,

        blur = {
            enabled = true,
            size = 12,
            passes = 3,
            noise = 0.015,
            vibrancy = 0.25,
            vibrancy_darkness = 0.2,
            popups = true,
            new_optimizations = true,
        },

        shadow = {
            enabled = true,
            range = 32,
            render_power = 3,
            offset = { 0, 8 },
            color = "rgba(0000008c)",
            color_inactive = "rgba(00000050)",
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        vrr = 1,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
    },
})

hl.curve("mac",    { type = "bezier", points = { { 0.32, 0.72 }, { 0, 1 } } })
hl.curve("macOut", { type = "bezier", points = { { 0.4, 0 },     { 1, 1 } } })

hl.animation({ leaf = "global",           enabled = true, speed = 6,   bezier = "mac" })
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 4.5, bezier = "mac",    style = "popin 90%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 3,   bezier = "macOut", style = "popin 92%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 5,   bezier = "mac" })
hl.animation({ leaf = "fadeIn",           enabled = true, speed = 3.5, bezier = "mac" })
hl.animation({ leaf = "fadeOut",          enabled = true, speed = 2.5, bezier = "macOut" })
hl.animation({ leaf = "layersIn",         enabled = true, speed = 3.5, bezier = "mac",    style = "fade" })
hl.animation({ leaf = "layersOut",        enabled = true, speed = 2.5, bezier = "macOut", style = "fade" })
hl.animation({ leaf = "border",           enabled = true, speed = 5,   bezier = "mac" })
hl.animation({ leaf = "borderangle",      enabled = false })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 5,   bezier = "mac",    style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4,   bezier = "mac",    style = "slidevert" })
