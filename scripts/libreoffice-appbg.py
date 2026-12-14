#!/usr/bin/env python3
"""LibreOffice: gekacheltes Hintergrundbild (grau, verrauscht) aus, stattdessen
Tokyo-Night-Farbe als App-Hintergrund. Mit Fenster-Deckkraft 0.85 wirkt das wie kitty.
LibreOffice muss dabei geschlossen sein, sonst überschreibt es die Datei beim Beenden."""
import pathlib, re

XCU = pathlib.Path.home() / ".config/libreoffice/4/user/registrymodifications.xcu"
BG = 0x1C1C1E  # Tahoe Purple bg
SCHEME = "/org.openoffice.Office.UI/ColorScheme/ColorSchemes/org.openoffice.Office.UI:ColorScheme['COLOR_SCHEME_LIBREOFFICE_DARK']/AppBackground"

items = {
    ("/org.openoffice.Office.Common/Appearance", "UseBmpForAppBack"): "false",
    (SCHEME, "Color"): str(BG),
}

s = XCU.read_text()
for (path, prop), value in items.items():
    pat = re.compile(r'<item oor:path="%s"><prop oor:name="%s" oor:op="fuse">.*?</item>\n?'
                     % (re.escape(path), prop), re.S)
    s = pat.sub("", s)
    item = f'<item oor:path="{path}"><prop oor:name="{prop}" oor:op="fuse"><value>{value}</value></prop></item>\n'
    s = s.replace("</oor:items>", item + "</oor:items>")
XCU.write_text(s)
print("LibreOffice-Hintergrund gesetzt.")
