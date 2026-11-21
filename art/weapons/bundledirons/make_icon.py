"""Draw the bundled irons' 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_BundledIrons.png and icon_preview_BundledIrons.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

RUBBER, RUBBER_LIGHT = (52, 52, 56), (92, 92, 98)

i = ic.Icon(butt=(3.0, 29.0), tip=(22.5, 9.5))
L = i.length
# three shafts and their grips
for v in (-1.3, 0.0, 1.3):
    i.quad(7.0, L - 2.0 + (v - 1.3) * 3.2, v - 0.42, v + 0.42, ic.STEEL_LIGHT if v < 1.0 else ic.STEEL)
i.quad(0.0, 8.0, -2.0, 2.0, RUBBER)
i.quad(0.0, 8.0, -0.7, -0.3, RUBBER_LIGHT)
i.quad(0.0, 8.0, 0.6, 1.0, RUBBER_LIGHT)
# the heads, towards the lower right, one behind another
for v, back in ((-1.3, 8.4), (0.0, 4.2), (1.3, 0.0)):
    u = L - back
    i.poly([(u - 2.4, v - 0.3), (u + 0.8, v - 0.6), (u + 1.9, v + 6.4), (u - 1.3, v + 7.4)], ic.STEEL_LIGHT)
    i.poly([(u - 0.2, v + 0.2), (u + 0.8, v - 0.6), (u + 1.9, v + 6.4), (u + 0.9, v + 6.7)], ic.STEEL_DARK)
    i.poly([(u - 1.9, v + 2.0), (u - 0.4, v + 1.8), (u + 0.3, v + 5.6), (u - 1.2, v + 5.9)], ic.RED)
# tape (the third turn is under the heads)
for u in (8.0, 12.8):
    i.quad(u, u + 1.9, -2.3, 2.3, ic.DUCT)
    i.quad(u, u + 1.9, 1.2, 2.3, ic.DUCT_DARK)
i.save(HERE, "Item_BundledIrons.png")
