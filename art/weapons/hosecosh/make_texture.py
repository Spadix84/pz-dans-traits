"""Paint the hose cosh's texture: HoseCosh.png, 128x128.

  python make_texture.py

The layout and measurements come from build_hosecosh.py; the materials from
../texture_common.py. The rubber is vanilla's hose's: near black with a grey shine.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_hosecosh as hc  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(hc.SIZE, hc.RECTS, seed=1997)
RUBBER = np.array([44, 46, 48]) / 255.0
RUBBER_SHINE = np.array([150, 154, 158]) / 255.0


# Once round the hose across the strip, the hand's end at the top
def hose(a, b, h, w):
    y = hc.Y0 + b * (hc.Y1 - hc.Y0)
    col = RUBBER * (1.0 + 0.10 * c.smooth(h, w, 60, 6))[..., None]
    shine = np.exp(-((a - 0.30) / 0.07) ** 2) + 0.45 * np.exp(-((a - 0.80) / 0.05) ** 2)
    col = mix(col, RUBBER_SHINE, 0.55 * shine * (0.8 + 0.2 * c.smooth(h, w, 40, 3)))
    # the ribs moulded into a garden hose, a little lighter
    rib = np.abs(((a * 8.0) % 1.0) - 0.5)
    col = mix(col, RUBBER * 1.5, 0.35 * band(rib, 0.0, 0.10, 0.04))
    # stretched pale over each lump of the filling, scuffed where it hits
    for ly, fat in hc.LUMPS:
        if fat > 1.03:
            col = mix(col, RUBBER * 1.9, 0.30 * band(y, ly - 0.012, ly + 0.012, 0.008))
    col = mix(col, RUBBER * 2.2, 0.35 * band(y, 0.19, 0.30, 0.02) * (c.smooth(h, w, 70, 14) > 0.45))
    # hands: a duller, cleaner stretch
    return mix(col, RUBBER * 0.85, 0.5 * band(y, -0.015, 0.075, 0.015))


def pinch(a, b, h, w):
    col = c.duct(a, b, h, w, across="a")
    return mix(col, tc.DUCT * 0.6, 0.6 * band(np.abs(b - 0.5), 0.0, 0.06, 0.03))   # the fold's crease


c.paint("hose", hose)
c.paint("tape", lambda a, b, h, w: c.duct(a * 2.0 % 1.0, b, h, w, across="b"))
c.paint("tape_edge", c.tape_edge)
c.paint("pinch", pinch)
c.save(os.path.join(HERE, hc.TEXTURE), empty=RUBBER)
