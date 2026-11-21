"""Draw the doorknob cudgel's 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_DoorknobCudgel.png and icon_preview_DoorknobCudgel.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

BRASS, BRASS_LIGHT, BRASS_DARK = (204, 176, 104), (246, 234, 178), (136, 108, 52)

i = ic.Icon(butt=(4.5, 27.5), tip=(22.0, 10.0))
L = i.length
h0 = L - 10.5                                    # where the head begins
k = L - 4.2                                      # where the knobs are
# the knobs: a neck and a ball each side, the lower right one in shadow
for s, ball in ((-1.0, BRASS), (1.0, BRASS)):
    i.quad(k - 0.8, k + 0.8, s * 1.6, s * 4.0, BRASS_DARK)
    i.quad(k - 2.1, k + 2.1, s * 1.9, s * 2.8, BRASS_DARK)
    i.dot(k, s * 5.4, 2.9, ball)
i.dot(k + 0.5, 6.0, 2.0, BRASS_DARK)
i.dot(k - 0.8, -6.2, 1.1, BRASS_LIGHT)
i.dot(k - 0.8, 4.6, 0.9, BRASS_LIGHT)
# the club: a slim grip, a thicker head, a pommel
i.quad(0.0, h0 + 0.6, -1.15, 1.15, ic.WOOD)
i.quad(0.0, h0 + 0.6, 0.55, 1.15, ic.WOOD_DARK)
i.quad(1.6, 7.6, -1.15, 1.15, ic.WOOD_DARK)
i.quad(-0.8, 0.8, -1.6, 1.6, ic.WOOD)
i.quad(h0, L, -2.1, 2.1, ic.WOOD)
i.quad(h0, L, 1.2, 2.1, ic.WOOD_DARK)
i.save(HERE, "Item_DoorknobCudgel.png")
