"""Paint the glass-edged paddle's texture: GlassEdgedPaddle.png, 256x256.

  python make_texture.py

The layout and measurements come from build_glasspaddle.py; the materials from
../texture_common.py. The orange varnished wood is vanilla's canoe paddle's, the olive
green its smashed bottle's.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_glasspaddle as gp  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(gp.SIZE, gp.RECTS, seed=1996)
VARNISH = np.array([196, 124, 54]) / 255.0
VARNISH_DARK = np.array([138, 80, 32]) / 255.0
BARE = np.array([214, 178, 124]) / 255.0
GLUE = np.array([226, 208, 150]) / 255.0
GLUE_DARK = np.array([150, 124, 70]) / 255.0
BLOOD = np.array([88, 22, 20]) / 255.0
GREEN = np.array([78, 112, 56]) / 255.0
BROWN = np.array([122, 74, 30]) / 255.0
CLEAR = np.array([168, 192, 196]) / 255.0


def varnished(h, w, along="v"):
    col = VARNISH * (1.0 + 0.10 * c.grain(h, w, along) + 0.05 * c.smooth(h, w, 10, 10))[..., None]
    return mix(col, VARNISH_DARK, 0.35 * (c.grain(h, w, along, fine=3.0, coarse=40.0) > 0.45))


def shaft(a, b, h, w):
    y = gp.SHAFT_Y0 + b * (gp.SHAFT_Y1 - gp.SHAFT_Y0)
    col = varnished(h, w)
    hand = band(y, gp.HAND_Y0, gp.HAND_Y1, 0.03)
    col = mix(col, BARE * 0.8, 0.5 * hand * (0.6 + 0.4 * c.smooth(h, w, 30, 5)))     # the varnish worn off
    face = (a * gp.SHAFT_N) % 1.0
    return col * (1.0 - 0.12 * np.abs(2.0 * face - 1.0) ** 2)[..., None]


def blade(a, b, h, w):
    z = (a - 0.5) * 2.0 * gp.BL_Z
    y = gp.BL_Y0 + b * (gp.BL_Y1 - gp.BL_Y0)
    hw = np.vectorize(gp.half_width)(y)
    col = varnished(h, w)
    # a spine down the middle, fading out, and the tip knocked back to bare wood
    spine = band(np.abs(z), 0.0, 0.006, 0.004) * np.clip((0.52 - y) / 0.12, 0, 1)
    col = mix(col, VARNISH * 1.14, 0.5 * spine)
    col = mix(col, BARE, np.clip((y - 0.612) / 0.02 + 0.5 * c.smooth(h, w, 20, 14) - 0.3, 0, 1))
    # the thinned edges, darker
    inset = hw - np.abs(z)                      # how far in from the edge
    col = mix(col, VARNISH_DARK, 0.35 * band(inset, -1.0, gp.BL_BEVEL, 0.004))
    # glue squeezed out along both edges where the glass is set, in runs and blobs
    glued = band(y, 0.398, 0.626, 0.006)
    blobs = np.clip(0.55 + 0.9 * c.smooth(h, w, 46, 30), 0, 1)
    reach = 0.0085 + 0.0060 * c.smooth(h, w, 30, 4)
    on = glued * band(inset, -1.0, reach, 0.0025) * blobs
    glue = mix(GLUE, GLUE_DARK, 0.5 * (c.smooth(h, w, 60, 40) > 0.3))
    col = mix(col, glue, 0.92 * on)
    # blood, heavier towards the leading edge and the far end
    lead = np.clip((-z + 0.02) / 0.07, 0, 1) * np.clip((y - 0.42) / 0.12, 0, 1)
    spat = (c.smooth(h, w, 34, 24) > 0.05) * (0.5 + 0.5 * c.smooth(h, w, 8, 8))
    return mix(col, BLOOD, 0.75 * lead * spat)


def glass(colour):
    def paint(a, b, h, w):
        col = colour * (1.0 + 0.10 * c.smooth(h, w, 5, 5))[..., None]
        # light catching the breaks: streaks from root to points, and a pale rim
        col = mix(col, colour * 1.55 + 0.10, 0.75 * band(np.abs(((a * 2.6 + b * 0.5) % 1.0) - 0.5), 0.0, 0.07, 0.03))
        col = mix(col, colour * 0.62, 0.6 * band(np.abs(((a * 2.6 + b * 0.5 + 0.2) % 1.0) - 0.5), 0.0, 0.05, 0.03))
        col = mix(col, colour * 1.7 + 0.14, 0.7 * band(b, 0.90, 1.4, 0.05))
        # its root buried in glue
        return mix(col, GLUE, np.clip((0.26 - b) / 0.10 + 0.4 * c.smooth(h, w, 5, 8), 0, 1))
    return paint


def grip(a, b, h, w):
    col = varnished(h, w, along="u")
    return mix(col, BARE * 0.8, 0.45 * (0.6 + 0.4 * c.smooth(h, w, 8, 8)))


c.paint("shaft", shaft)
c.paint("blade", blade)
c.paint("glass_green", glass(GREEN))
c.paint("glass_brown", glass(BROWN))
c.paint("glass_clear", glass(CLEAR))
c.paint("grip", grip)
c.paint("tape", lambda a, b, h, w: c.duct(a, b, h, w, across="b"))
c.paint("tape_edge", c.tape_edge)
c.paint("end", lambda a, b, h, w: c.end_grain(a, b, h, w, colour=VARNISH))
c.save(os.path.join(HERE, gp.TEXTURE), empty=VARNISH * 0.8)
