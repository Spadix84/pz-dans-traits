"""Paint the loaded lacrosse stick's texture: LoadedLacrosseStick.png, 256x256.

  python make_texture.py

The layout and measurements come from build_lacrosse.py; the materials from
../texture_common.py. The wood, the dark grey head and the grey net are vanilla's
lacrosse stick's colours.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_lacrosse as lx  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(lx.SIZE, lx.RECTS, seed=1995)
PLASTIC = np.array([62, 62, 66]) / 255.0
PLASTIC_PALE = np.array([104, 104, 110]) / 255.0
STRING = np.array([196, 194, 186]) / 255.0
SHADOW = np.array([44, 44, 48]) / 255.0
BRASS = np.array([190, 158, 84]) / 255.0
BRASS_DARK = np.array([122, 96, 44]) / 255.0


def shaft(a, b, h, w):
    y = lx.SHAFT_Y0 + b * (lx.SHAFT_Y1 - lx.SHAFT_Y0)
    col = tc.WOOD * (1.0 + 0.08 * c.grain(h, w, "v") + 0.04 * c.smooth(h, w, 40, 4))[..., None]
    grip = band(y, lx.GRIP_Y0, lx.GRIP_Y1, 0.03)
    col = mix(col, tc.WOOD * 0.62, 0.6 * grip * (0.7 + 0.3 * c.smooth(h, w, 30, 5)))
    face = (a * lx.SHAFT_N) % 1.0
    return col * (1.0 - 0.12 * np.abs(2.0 * face - 1.0) ** 2)[..., None]


def plastic(a, b, h, w):
    col = PLASTIC * (1.0 + 0.06 * c.smooth(h, w, 30, 6))[..., None]
    # scuffed pale along its corners
    corner = np.abs(((a * 4.0) % 1.0) - 0.5) * 2.0
    col = mix(col, PLASTIC_PALE, 0.5 * band(corner, 0.82, 1.2, 0.08))
    return mix(col, PLASTIC_PALE, 0.25 * (c.smooth(h, w, 60, 8) > 0.6))


def hoop(a, b, h, w):
    col = plastic(a, b, h, w)
    # the stringing holes down the sidewalls
    holes = band((b * 26.0) % 1.0, 0.35, 0.65, 0.08) * band(b, 0.06, 0.94, 0.02)
    side = band(np.abs(((a * 4.0 + 0.5) % 2.0) - 1.0), 0.0, 0.42, 0.1)
    return mix(col, SHADOW * 0.6, 0.75 * holes * side)


def net(a, b, h, w):
    """Looking into the pocket: a diamond mesh of pale string over shadow, darker where
    it hangs deepest, with the weight's shape pressing through."""
    x = (a - 0.5) * 2.0 * lx.NET_X
    y = lx.NET_Y1 - b * (lx.NET_Y1 - lx.NET_Y0)
    cell = 0.0125
    u, v = (x + y) / cell, (x - y) / cell
    strings = np.maximum(band(np.abs((u % 1.0) - 0.5), 0.33, 0.6, 0.06), band(np.abs((v % 1.0) - 0.5), 0.33, 0.6, 0.06))
    r = np.sqrt(((x - lx.POCKET[0]) / 0.055) ** 2 + ((y - lx.POCKET[1]) / 0.085) ** 2)
    depth = np.clip(1.0 - r, 0.0, 1.0)
    ground = SHADOW * (1.0 - 0.35 * depth)[..., None]
    string = STRING * (1.0 - 0.38 * depth + 0.06 * c.smooth(h, w, 30, 30))[..., None]
    col = mix(ground, string, strings)
    # grubby, and the shooting strings across the top
    col = mix(col, tc.WOOD * 0.55, 0.22 * (c.smooth(h, w, 14, 12) > 0.35))
    for sy in (0.628, 0.642):
        col = mix(col, STRING * 0.95, 0.9 * band(y, sy - 0.0022, sy + 0.0022, 0.001))
    return col


def lock(a, b, h, w):
    col = BRASS * (1.0 + 0.06 * c.grain(h, w, "u", fine=1.0, coarse=24.0))[..., None]
    col = mix(col, BRASS_DARK, band(np.maximum(np.abs(a - 0.5), np.abs(b - 0.5)), 0.44, 0.6, 0.03))
    col = mix(col, tc.WHITE, 0.30 * band(a + 0.5 * b, 0.30, 0.42, 0.05))
    # the keyway and a maker's stamp
    key = band(np.sqrt((a - 0.5) ** 2 + ((b - 0.62) * 1.2) ** 2), 0.0, 0.085, 0.02)
    col = mix(col, tc.STEEL, key)
    col = mix(col, tc.BLACK, band(np.abs(a - 0.5), 0.0, 0.016, 0.006) * band(b, 0.56, 0.70, 0.02))
    return mix(col, BRASS_DARK, 0.7 * band(b, 0.20, 0.27, 0.02) * band(a, 0.30, 0.70, 0.02))


def lock_side(a, b, h, w):
    col = BRASS * 0.86 * (1.0 + 0.06 * c.grain(h, w, "u", fine=1.0, coarse=24.0))[..., None]
    # the laminations of a cheap padlock
    return mix(col, BRASS_DARK, 0.6 * band((b * 5.0) % 1.0, 0.0, 0.18, 0.05))


def shackle(a, b, h, w):
    col = c.steel(a, b, h, w, along="u")
    return mix(col, tc.STEEL_BRIGHT, 0.6 * band(b, 0.2, 0.45, 0.1))


c.paint("shaft", shaft)
c.paint("hoop", hoop)
c.paint("net", net)
c.paint("lock", lock)
c.paint("lock_side", lock_side)
c.paint("shackle", shackle)
c.paint("strap", lambda a, b, h, w: c.duct(a, b, h, w, across="b"))
c.paint("throat", plastic)
c.paint("end", c.end_grain)
c.save(os.path.join(HERE, lx.TEXTURE))
