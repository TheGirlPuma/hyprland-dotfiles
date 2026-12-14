local scripts = "~/.config/hypr/scripts/"

hl.on("hyprland.start", function()
    -- Desktop
    hl.exec_cmd("swaync")   -- Mitteilungen + Kontrollzentrum
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    hl.exec_cmd(scripts .. "wallpaper.sh")
    hl.exec_cmd("qs -c dock")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Geräte & Helfer
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd(scripts .. "volume-startup.sh")
    hl.exec_cmd(scripts .. "bluetooth-startup.sh")
    hl.exec_cmd(scripts .. "gaming-performance.sh")
    hl.exec_cmd("~/.config/waybar/scripts/hs80-battery-watch.py")
    hl.exec_cmd("~/.config/waybar/scripts/gpu-temp-watch.py")

    hl.exec_cmd(scripts .. "start-waybar.sh")
end)

-- Waybar bei jedem Reload neu starten (Lock im Skript verhindert Doppelstart)
hl.on("config.reloaded", function()
    hl.exec_cmd(scripts .. "start-waybar.sh")
end)
