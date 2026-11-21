"""Draw the Millwall brick's 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_MillwallBrick.png and icon_preview_MillwallBrick.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

PAPER, PAPER_DARK, INK = (232, 228, 212), (176, 172, 158), (96, 94, 94)
STRING, STRING_DARK = (186, 156, 100), (132, 106, 62)

i = ic.Icon(butt=(6.0, 26.0), tip=(24.0, 8.0))
L = i.length
W = 4.2                                          # half its depth
# the body, the fold rounded over at the far end
i.quad(0.0, L - 2.4, -W, W, PAPER)
i.dot(L - 3.2, -W + 2.8, 2.8, PAPER)
i.dot(L - 3.2, W - 2.8, 2.8, PAPER)
i.quad(L - 3.2, L - 0.4, -W + 2.8, W - 2.8, PAPER)
# the underside in shadow, and the line where the two halves meet
i.quad(0.0, L - 2.6, W - 1.3, W, PAPER_DARK)
i.quad(0.0, L - 1.2, -0.3, 0.3, PAPER_DARK)
# print: short grey lines across each half
for n, u in enumerate([2.2 + 1.7 * k for k in range(12)]):
    if u > L - 3.6:
        break
    i.quad(u, u + 0.7, -W + 0.9, -0.9 - (n % 3) * 0.5, INK)
    i.quad(u, u + 0.7, 0.9 + (n % 2) * 0.6, W - 1.6, INK)
# a headline
i.quad(8.6, 10.6, -W + 0.8, -0.8, (52, 50, 50))
# the cut ends at the hand's end: page edges
i.quad(-0.2, 0.9, -W, W, PAPER_DARK)
# two bindings of string
for u in (4.6, L - 8.6):
    i.quad(u, u + 2.0, -W - 0.5, W + 0.5, STRING)
    i.quad(u + 0.8, u + 1.2, -W - 0.5, W + 0.5, STRING_DARK)
    i.quad(u, u + 2.0, W - 0.7, W + 0.5, STRING_DARK)
i.save(HERE, "Item_MillwallBrick.png")
