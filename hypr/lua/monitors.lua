-- DP-1 = MSI MAG274Q, Hauptmonitor bei 0x0
-- HDMI-A-1 = Dell U2417H, links daneben, unten bündig (1080 + 360 = 1440)
hl.monitor({ output = "DP-1",     mode = "2560x1440@144", position = "0x0",       scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60",  position = "-1920x360", scale = 1 })

-- Feste Desktops pro Monitor — jede Leiste zeigt nur die eigenen
-- MSI (DP-1): 1 = Gaming ohne Abstände, 2 = Arbeit
-- Dell (HDMI-A-1): 3, 4 = Untapped.gg (MTGA-Tracker)
hl.workspace_rule({ workspace = "1", monitor = "DP-1", default = true, persistent = true, gaps_in = 0, gaps_out = 0 })
hl.workspace_rule({ workspace = "2", monitor = "DP-1", persistent = true })
hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1", default = true, persistent = true })
hl.workspace_rule({ workspace = "4", monitor = "HDMI-A-1", persistent = true })
