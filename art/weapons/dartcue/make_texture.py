"""Paint the dart cue's texture: DartCue.png, 256x256.

  python make_texture.py

The layout and measurements come from build_dartcue.py; the materials from
../texture_common.py. The cue's maple, dark points, dark butt, white ferrule and blue tip
are vanilla's pool cue's.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_dartcue as dc  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(dc.SIZE, dc.RECTS, seed=1997)
MAPLE = np.array([228, 190, 132]) / 255.0
STAIN = np.array([94, 48, 36]) / 255.0
BUTT = np.array([38, 22, 16]) / 255.0
LINEN = np.array([214, 208, 192]) / 255.0
CHALK = np.array([70, 108, 168]) / 255.0
BRASS = np.array([196, 160, 82]) / 255.0
BRASS_DARK = np.array([116, 88, 38]) / 255.0
YELLOW = np.array([222, 186, 52]) / 255.0
BLOOD = np.array([88, 22, 20]) / 255.0


def cue(a, b, h, w):
    y = dc.CUE_Y0 + b * (dc.CUE_Y1 - dc.CUE_Y0)
    col = MAPLE * (1.0 + 0.05 * c.grain(h, w, "v") + 0.03 * c.smooth(h, w, 40, 4))[..., None]
    # four dark points rising out of the butt into the maple
    saw = np.abs(((a * 4.0) % 1.0) - 0.5) * 2.0                      # 0 at a point's middle
    reach = dc.WRAP_Y1 + (dc.POINTS_Y1 - dc.WRAP_Y1) * (1.0 - saw)
    col = mix(col, STAIN, band(y, -1.0, reach, 0.004))
    # the wrap: pale linen flecked with black, and the dark butt below it
    wrap = band(y, dc.WRAP_Y0, dc.WRAP_Y1, 0.003)
    linen = LINEN * (1.0 + 0.06 * c.smooth(h, w, 120, 10))[..., None]
    linen = mix(linen, tc.BLACK, 0.8 * (c.smooth(h, w, 150, 16) > 0.42))
    linen = mix(linen, tc.WOOD * 0.6, 0.35 * (0.5 + 0.5 * c.smooth(h, w, 20, 4)))     # years of hands
    col = mix(col, linen, wrap)
    col = mix(col, BUTT, band(y, -1.0, dc.WRAP_Y0, 0.003))
    col = mix(col, tc.WHITE, band(y, dc.WRAP_Y0 - 0.006, dc.WRAP_Y0 - 0.002, 0.001))     # a ring of inlay
    col = mix(col, tc.BLACK, band(y, -1.0, dc.CUE_Y0 + 0.012, 0.002))                    # the bumper
    # ferrule and chalked tip, and what the darts have been in
    col = mix(col, tc.WHITE, band(y, dc.FERRULE_Y0, 1.0, 0.002))
    col = mix(col, CHALK, band(y, dc.CUE_Y1 - 0.007, 1.0, 0.002))
    col = mix(col, BLOOD, 0.6 * band(y, 0.50, 1.0, 0.05) * (c.smooth(h, w, 60, 8) > 0.3))
    face = (a * dc.CUE_N) % 1.0
    return col * (1.0 - 0.12 * np.abs(2.0 * face - 1.0) ** 2)[..., None]


def barrel(a, b, h, w):
    wave = 0.5 + 0.5 * np.cos(2.0 * np.pi * (a - 0.2))
    col = mix(BRASS_DARK, BRASS, np.clip(wave * 1.5, 0, 1))
    col = mix(col, BRASS * 1.3, np.clip((wave - 0.75) / 0.25, 0, 1))
    # knurled rings for the fingers
    return mix(col, BRASS_DARK * 0.8, 0.75 * band((b * 9.0) % 1.0, 0.0, 0.38, 0.1) * band(b, 0.2, 0.86, 0.03))


def flight(colour):
    def paint(a, b, h, w):
        col = colour * (1.0 + 0.05 * c.smooth(h, w, 8, 8))[..., None]
        col = mix(col, tc.WHITE, band(np.abs(a - 0.5), 0.16, 0.24, 0.02) * band(b, 0.0, 0.8, 0.05))    # a stripe each vane
        col = mix(col, tc.BLACK, band(np.abs(a - 0.5), 0.0, 0.035, 0.01))                           # the stem's slot
        return col * (1.0 - 0.22 * b)[..., None]
    return paint


c.paint("cue", cue)
c.paint("barrel", barrel)
c.paint("stem", lambda a, b, h, w: tc.BLACK * (1.0 + 0.3 * band(a, 0.3, 0.5, 0.1))[..., None])
c.paint("point", lambda a, b, h, w: mix(c.steel(a, b, h, w, along="v"), tc.STEEL_BRIGHT, 0.6 * band(a, 0.3, 0.5, 0.1)))
c.paint("flight_red", flight(tc.RED))
c.paint("flight_blue", flight(tc.BLUE))
c.paint("flight_yellow", flight(YELLOW))
c.paint("bind", lambda a, b, h, w: mix(c.duct(a, b, h, w, across="b"), BLOOD, 0.3 * (c.smooth(h, w, 6, 14) > 0.5)))
c.paint("bind_edge", c.tape_edge)
c.paint("end", lambda a, b, h, w: tc.BLACK * (1.0 + 0.1 * c.smooth(h, w, 5, 5))[..., None])
c.paint("tip", lambda a, b, h, w: CHALK * (1.0 + 0.1 * c.smooth(h, w, 5, 5))[..., None])
c.save(os.path.join(HERE, dc.TEXTURE), empty=MAPLE * 0.8)
