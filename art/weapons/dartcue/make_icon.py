"""Draw the dart cue's 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_DartCue.png and icon_preview_DartCue.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

MAPLE, MAPLE_DARK = (232, 196, 138), (176, 138, 88)
STAIN, BUTT, LINEN = (112, 58, 42), (48, 30, 24), (220, 214, 198)
BRASS, YELLOW = (214, 176, 82), (232, 196, 56)

i = ic.Icon(butt=(2.5, 29.5), tip=(22.5, 9.5))
L = i.length
# the cue: dark butt, linen wrap, stained points running out into maple
i.quad(0.0, L, -1.0, 1.0, MAPLE)
i.quad(0.0, L, 0.4, 1.0, MAPLE_DARK)
i.poly([(7.5, -1.0), (15.0, 0.0), (7.5, 1.0)], STAIN)
i.quad(0.0, 2.4, -1.2, 1.2, BUTT)
i.quad(2.4, 7.6, -1.2, 1.2, LINEN)
i.quad(2.4, 7.6, 0.5, 1.2, (168, 162, 148))
# the darts' flights, standing off behind the tip
for v, colour in ((-3.4, ic.RED), (3.4, YELLOW), (0.0, ic.BLUE)):
    u = L - 9.2
    i.poly([(u, v - 1.5), (u + 1.6, v - 2.0), (u + 5.0, v * 0.55 - 0.3), (u + 5.0, v * 0.55 + 0.3), (u + 1.6, v + 2.0), (u, v + 1.5)], colour)
    i.poly([(u + 4.6, v * 0.6 - 0.35), (L - 1.0, v * 0.42 - 0.35), (L - 1.0, v * 0.42 + 0.35), (u + 4.6, v * 0.6 + 0.35)], ic.BLACK)
# barrels, a turn of tape, and the points
for v in (-1.5, 0.0, 1.5):
    i.quad(L - 2.0, L + 3.2, v - 0.75, v + 0.75, BRASS)
    i.poly([(L + 3.2, v - 0.45), (L + 8.2, v * 0.45), (L + 3.2, v + 0.45)], ic.STEEL_LIGHT)
i.quad(L - 1.4, L + 1.6, -2.7, 2.7, ic.DUCT)
i.quad(L - 1.4, L + 1.6, 1.6, 2.7, ic.DUCT_DARK)
i.save(HERE, "Item_DartCue.png")
