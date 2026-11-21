"""Draw the hose cosh's 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_HoseCosh.png and icon_preview_HoseCosh.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

RUBBER, RUBBER_LIGHT, RUBBER_DARK = (62, 64, 68), (136, 140, 146), (36, 37, 40)

i = ic.Icon(butt=(4.0, 27.0), tip=(25.0, 8.0))
L = i.length
W = 1.9                                          # half the hose's thickness


def droop(u):
    """The far end sags towards the lower right."""
    t = max(0.0, (u - 9.0) / (L - 9.0))
    return 3.2 * t * t


# the hose, in short straight pieces along its curve
STEPS = 14
for n in range(STEPS):
    u0, u1 = L * n / STEPS, L * (n + 1) / STEPS + 0.2
    d0, d1 = droop(u0), droop(u1)
    i.poly([(u0, d0 - W), (u1, d1 - W), (u1, d1 + W), (u0, d0 + W)], RUBBER)
    i.poly([(u0, d0 + W * 0.35), (u1, d1 + W * 0.35), (u1, d1 + W), (u0, d0 + W)], RUBBER_DARK)
    i.poly([(u0, d0 - W * 0.75), (u1, d1 - W * 0.75), (u1, d1 - W * 0.25), (u0, d0 - W * 0.25)], RUBBER_LIGHT)
# lumps of the filling
for u in (11.0, 16.5, 22.0):
    i.dot(u, droop(u) - 0.2, 2.3, RUBBER)
    i.dot(u - 0.4, droop(u) - 1.0, 0.8, RUBBER_LIGHT)
# both ends folded over and taped
for u0, u1, tip in ((0.0, 4.2, -1.6), (L - 4.2, L, L + 1.6)):
    d = droop((u0 + u1) / 2.0)
    i.quad(u0, u1, d - W - 0.6, d + W + 0.6, ic.DUCT)
    i.quad(u0, u1, d + W - 0.5, d + W + 0.6, ic.DUCT_DARK)
    near = u0 if tip < u0 else u1
    i.poly([(near, d - W - 0.3), (tip, d - 0.8), (tip, d + 0.8), (near, d + W + 0.3)], ic.DUCT_DARK)
i.save(HERE, "Item_HoseCosh.png")
