-- Scrolling wie niri: Fenster liegen als Spalten nebeneinander.
-- Ein einzelnes Fenster füllt den Bildschirm, Super+R schaltet Breiten durch.

hl.config({
    general = {
        layout = "scrolling",
    },

    scrolling = {
        column_width = 0.5,
        explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
        fullscreen_on_one_column = true,
        follow_focus = true,
    },
})
