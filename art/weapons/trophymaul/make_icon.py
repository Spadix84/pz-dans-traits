"""Draw the trophy maul's 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_TrophyMaul.png and icon_preview_TrophyMaul.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

GOLD, GOLD_LIGHT, GOLD_DARK = (222, 184, 72), (250, 234, 150), (150, 114, 38)
WALNUT, WALNUT_DARK = (104, 66, 42), (70, 44, 30)

i = ic.Icon(butt=(3.5, 28.5), tip=(21.0, 11.0))
L = i.length
t = L - 3.6                                      # where the trophy crosses the handle
# the handle
i.quad(0.0, L, -1.05, 1.05, ic.WOOD)
i.quad(0.0, L, 0.45, 1.05, ic.WOOD_DARK)
i.quad(1.5, 8.0, -1.05, 1.05, ic.WOOD_DARK)
# the cup, towards the upper left, with a handle each side
for s in (-1.0, 1.0):
    i.poly([(t + s * 2.6, -4.4), (t + s * 5.0, -5.0), (t + s * 5.4, -7.6), (t + s * 3.4, -8.6),
            (t + s * 3.2, -7.6), (t + s * 4.3, -7.2), (t + s * 4.1, -5.8), (t + s * 2.8, -5.5)], GOLD_DARK)
i.poly([(t - 1.3, -2.6), (t + 1.3, -2.6), (t + 3.6, -9.6), (t - 3.6, -9.6)], GOLD)
i.poly([(t - 0.2, -2.6), (t + 1.3, -2.6), (t + 3.6, -9.6), (t + 1.2, -9.6)], GOLD_DARK)
i.poly([(t - 2.4, -4.6), (t - 1.5, -4.6), (t - 2.3, -9.0), (t - 3.2, -9.0)], GOLD_LIGHT)
i.quad(t - 3.6, t + 3.6, -10.3, -9.4, GOLD_LIGHT)
# the stem, and the base towards the lower right: the face that hits
i.quad(t - 0.7, t + 0.7, -2.8, 2.6, GOLD)
i.quad(t - 2.0, t + 2.0, 2.2, 3.2, GOLD)
i.quad(t - 3.0, t + 3.0, 3.0, 6.4, WALNUT)
i.quad(t - 3.0, t + 3.0, 5.4, 6.4, WALNUT_DARK)
i.quad(t - 1.3, t + 1.3, 3.8, 5.0, GOLD_LIGHT)
# the binding, wound crosswise
i.quad(t - 2.4, t + 2.4, -1.9, 1.9, ic.DUCT)
i.poly([(t - 2.4, -1.9), (t - 1.6, -1.9), (t + 2.4, 1.9), (t + 1.6, 1.9)], ic.DUCT_DARK)
i.poly([(t + 2.4, -1.9), (t + 1.6, -1.9), (t - 2.4, 1.9), (t - 1.6, 1.9)], ic.DUCT_DARK)
i.save(HERE, "Item_TrophyMaul.png")
