# recolor.py <color> <out dir> <places dir>...
# writes to <out dir> the svgs of the places dirs that use gnome's blue palette, with every blue
# moved to the hue of <color>. saturation and lightness stay, so the shades keep their contrast.
# only the palette is touched, the blue logos on some folders (onedrive, docker...) aren't.
# a later places dir wins over an earlier one, like morewaita over adwaita
import colorsys
import os
import re
import sys

PALETTE = {
    "#99c1f1", "#62a0ea", "#3584e4", "#1c71d8", "#1a5fb4",  # gnome blue 1-5
    "#438de6", "#3f8ae5", "#3a87e5", "#14498a",  # adwaita folder shades
    "#a4caee", "#afd4ff", "#c0d5ea",  # adwaita folder highlights
}

color, out, *sources = sys.argv[1:]
hue = colorsys.rgb_to_hls(*(int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)))[0]


def recolor(match):
    old = match.group(0)
    if old.lower() not in PALETTE:
        return old
    _, l, s = colorsys.rgb_to_hls(*(int(old[i:i + 2], 16) / 255 for i in (1, 3, 5)))
    return "#" + "".join(f"{round(c * 255):02x}" for c in colorsys.hls_to_rgb(hue, l, s))


os.makedirs(out, exist_ok=True)
for source in sources:
    for name in sorted(os.listdir(source)):
        if not name.endswith(".svg"):
            continue
        with open(os.path.join(source, name)) as f:
            svg = f.read()
        recolored = re.sub(r"#[0-9a-fA-F]{6}\b", recolor, svg)
        target = os.path.join(out, name)
        if recolored != svg:
            with open(target, "w") as f:
                f.write(recolored)
        elif os.path.exists(target):
            # the later theme has its own icon without the palette, the inherited one shows
            os.remove(target)
