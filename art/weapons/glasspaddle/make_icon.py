"""Draw the glass-edged paddle's 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_GlassEdgedPaddle.png and icon_preview_GlassEdgedPaddle.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

VARNISH, VARNISH_DARK = (206, 132, 60), (148, 88, 38)
GREEN, BROWN, CLEAR = (96, 150, 70), (150, 92, 38), (196, 222, 226)

i = ic.Icon(butt=(2.5, 29.5), tip=(13.5, 18.5))
L = i.length
# the shaft and its palm grip
i.quad(0.0, L + 1.0, -1.0, 1.0, VARNISH)
i.quad(0.0, L + 1.0, 0.4, 1.0, VARNISH_DARK)
i.quad(-0.9, 0.7, -2.4, 2.4, VARNISH_DARK)
# the glass, behind the blade: shards out past both edges
b0 = L + 3.2
shards = [(0.2, 3.0), (3.6, 4.0), (7.0, 3.0), (10.4, 3.8)]
for k, (du, out) in enumerate(shards):
    for side, shift in ((1.0, 0.0), (-1.0, 1.4)):
        u = b0 + du + shift
        edge = 3.0 if 2.0 < du < 11.0 else 2.4
        colour = (GREEN, BROWN, CLEAR)[(k + (side < 0)) % 3]
        i.poly([(u - 1.6, side * (edge - 0.6)), (u + 0.6, side * (edge + out)), (u + 1.9, side * (edge - 0.6))], colour)
# the blade
blade = [(L, 1.0), (L + 3.0, 2.9), (L + 8.0, 3.7), (L + 14.0, 3.3), (L + 17.0, 1.6)]
i.poly(blade + [(u, -v) for u, v in blade[::-1]], VARNISH)
i.poly(blade + [(L + 17.0, 0.9), (L + 13.0, 2.2), (L + 4.0, 1.8), (L, 0.4)], VARNISH_DARK)
# two turns of tape
for u in (L + 6.2, L + 12.6):
    i.quad(u, u + 1.5, -3.9, 3.9, ic.DUCT)
    i.quad(u, u + 1.5, 2.4, 3.9, ic.DUCT_DARK)
i.save(HERE, "Item_GlassEdgedPaddle.png")
