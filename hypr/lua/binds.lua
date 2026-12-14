local mainMod     = "SUPER"
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "rofi -replace -show drun -theme ~/.config/rofi/spotlight-dark.rasi"
local scripts     = "~/.config/hypr/scripts/"

local function mod(keys) return mainMod .. " + " .. keys end

-- Mehrere Dispatcher auf einer Taste nacheinander ausführen
local function chain(...)
    local dsps = { ... }
    return function()
        for _, d in ipairs(dsps) do hl.dispatch(d) end
    end
end

-- --- Apps ---
hl.bind(mod("Return"),      hl.dsp.exec_cmd(terminal))
hl.bind(mod("E"),           hl.dsp.exec_cmd(fileManager))
hl.bind(mod("D"),           hl.dsp.exec_cmd(menu))
hl.bind(mod("Space"),       hl.dsp.exec_cmd(menu))
hl.bind(mod("H"),           hl.dsp.exec_cmd(scripts .. "shortcuts-help.sh"))
hl.bind(mod("L"),           hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))
hl.bind(mod("M"),           hl.dsp.exit())
hl.bind(mod("SHIFT + A"),   hl.dsp.exec_cmd("qs -c dock ipc call audio toggle"))
hl.bind(mod("SHIFT + G"),   hl.dsp.exec_cmd(scripts .. "ac-release-mouse.sh"))
hl.bind(mod("SHIFT + V"),   hl.dsp.exec_cmd(scripts .. "clipboard-picker.sh"))
hl.bind(mod("B"),           hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))

-- --- Fenster ---
hl.bind(mod("Q"),           hl.dsp.window.close())
hl.bind(mod("N"),           hl.dsp.exec_cmd("swaync-client -t -sw"))   -- Kontrollzentrum
hl.bind(mod("V"),           chain(hl.dsp.window.float(), hl.dsp.window.center()))
hl.bind(mod("P"),           hl.dsp.window.pin())
hl.bind(mod("Up"),          hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod("F"),           hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod("SHIFT + F"),   hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod("Down"),        hl.dsp.exec_cmd(scripts .. "minimize-active.sh"))
hl.bind(mod("comma"),       hl.dsp.workspace.toggle_special("minimized"))
hl.bind(mod("SHIFT + comma"), hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
hl.bind("ALT + Tab",         chain(hl.dsp.window.cycle_next(), hl.dsp.window.bring_to_top()))
hl.bind("ALT + SHIFT + Tab", chain(hl.dsp.window.cycle_next({ next = false }), hl.dsp.window.bring_to_top()))

-- --- Scrolling: Spalten ---
hl.bind(mod("Left"),          hl.dsp.focus({ direction = "left" }))
hl.bind(mod("Right"),         hl.dsp.focus({ direction = "right" }))
hl.bind(mod("SHIFT + Left"),  hl.dsp.layout("swapcol l"))
hl.bind(mod("SHIFT + Right"), hl.dsp.layout("swapcol r"))
hl.bind(mod("R"),             hl.dsp.layout("colresize +conf"))
hl.bind(mod("SHIFT + R"),     hl.dsp.layout("colresize -conf"))
hl.bind(mod("C"),             hl.dsp.layout("fit active"))
hl.bind(mod("minus"),         hl.dsp.layout("colresize -0.05"), { repeating = true })
hl.bind(mod("plus"),          hl.dsp.layout("colresize +0.05"), { repeating = true })

-- Größe per Tastatur (schwebende Fenster)
hl.bind(mod("ALT + Left"),  hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
hl.bind(mod("ALT + Right"), hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
hl.bind(mod("ALT + Up"),    hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
hl.bind(mod("ALT + Down"),  hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })

-- --- Maus ---
-- Klick neben Rofi schließt es (non_consuming: der Klick geht trotzdem durch)
hl.bind("mouse:272",             hl.dsp.exec_cmd(scripts .. "rofi-click-outside.sh"), { non_consuming = true })
hl.bind(mod("mouse:272"),        hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod("mouse:273"),        hl.dsp.window.resize(), { mouse = true })
hl.bind(mod("mouse_down"),       hl.dsp.focus({ direction = "right" }))
hl.bind(mod("mouse_up"),         hl.dsp.focus({ direction = "left" }))
hl.bind(mod("CTRL + mouse_down"), hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod("CTRL + mouse_up"),   hl.dsp.focus({ workspace = "m-1" }))

-- --- Desktops ---
for i = 1, 9 do
    hl.bind(mod(tostring(i)),            hl.dsp.focus({ workspace = tostring(i) }))
    hl.bind(mod("SHIFT + " .. i),        hl.dsp.window.move({ workspace = tostring(i), follow = true }))
end

hl.bind(mod("Tab"),          hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod("CTRL + Right"), hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod("CTRL + Left"),  hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mod("CTRL + D"),     hl.dsp.focus({ workspace = "emptym" }))
hl.bind(mod("CTRL + F4"),    hl.dsp.exec_cmd(scripts .. "close-workspace.sh"))

-- Desktop auf anderen Monitor
hl.bind(mod("SHIFT + M"),         hl.dsp.exec_cmd(scripts .. "toggle-workspace-monitor.sh"))
hl.bind(mod("SHIFT + ALT + Left"),  hl.dsp.workspace.move({ monitor = "HDMI-A-1" }))
hl.bind(mod("SHIFT + ALT + Right"), hl.dsp.workspace.move({ monitor = "DP-1" }))

-- --- Screenshots ---
hl.bind(mod("S"), hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
hl.bind("Print",  hl.dsp.exec_cmd('grim -g "$(slurp -d)" - | wl-copy && notify-send "Screenshot" "In die Zwischenablage kopiert"'))

-- --- Lautstärke & Media ---
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause",       hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
