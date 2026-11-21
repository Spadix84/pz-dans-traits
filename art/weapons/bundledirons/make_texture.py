"""Paint the bundled irons' texture: BundledIrons.png, 256x256.

  python make_texture.py

The layout and measurements come from build_bundledirons.py; the materials from
../texture_common.py. Grey steel and a dark grip, as vanilla's golf club.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_bundledirons as bi  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(bi.SIZE, bi.RECTS, seed=1998)
RUBBER = np.array([44, 44, 48]) / 255.0
BLOOD = np.array([88, 22, 20]) / 255.0


def grip(a, b, h, w):
    col = RUBBER * (1.0 + 0.10 * c.smooth(h, w, 40, 6))[..., None]
    # a wound grip: a pale seam spiralling down it, and a cap at each end
    col = mix(col, RUBBER * 1.7, 0.7 * band((b * 9.0 + a) % 1.0, 0.0, 0.12, 0.04))
    col = mix(col, RUBBER * 0.6, band(b, -1.0, 0.05, 0.01))
    return mix(col, RUBBER * 0.6, band(b, 0.95, 2.0, 0.01))


def shaft(a, b, h, w):
    """Chromed steel, stepped down towards the head."""
    wave = 0.5 + 0.5 * np.cos(2.0 * np.pi * (a - 0.15))
    col = mix(tc.STEEL_DARK, tc.STEEL, np.clip(wave * 1.6, 0, 1))
    col = mix(col, tc.STEEL_BRIGHT, np.clip((wave - 0.7) / 0.3, 0, 1))
    steps = band((b * 14.0) % 1.0, 0.0, 0.10, 0.04) * band(b, 0.25, 0.95, 0.03)
    col = mix(col, tc.STEEL_DARK * 0.8, 0.6 * steps)
    return mix(col, tc.RUST, 0.25 * (c.smooth(h, w, 60, 5) > 0.55))


def hosel(a, b, h, w):
    wave = 0.5 + 0.5 * np.cos(2.0 * np.pi * (a - 0.15))
    col = mix(tc.STEEL_DARK, tc.STEEL, np.clip(wave * 1.6, 0, 1))
    col = mix(col, tc.BLACK, band(b, -1.0, 0.2, 0.03))                  # the ferrule
    return mix(col, tc.STEEL_DARK * 0.8, band(b, 0.5, 0.56, 0.02))


def face(a, b, h, w):
    col = c.steel(a, b, h, w, along="u")
    # score lines across the middle of the face, a worn patch where the ball is hit
    lines = band((b * 11.0) % 1.0, 0.0, 0.28, 0.08) * band(a, 0.22, 0.86, 0.03) * band(b, 0.18, 0.9, 0.03)
    col = mix(col, tc.STEEL_DARK * 0.8, 0.8 * lines)
    r = np.sqrt(((a - 0.56) / 0.26) ** 2 + ((b - 0.6) / 0.34) ** 2)
    col = mix(col, tc.STEEL_BRIGHT, 0.45 * np.clip(1.0 - r, 0, 1))
    # and what it has been hitting since
    col = mix(col, BLOOD, 0.7 * (c.smooth(h, w, 9, 14) > 0.32) * np.clip(1.25 - r, 0, 1))
    return mix(col, tc.STEEL_DARK, band(np.minimum(np.minimum(a, 1.0 - a), np.minimum(b, 1.0 - b)), -1.0, 0.04, 0.03))


def back(a, b, h, w):
    col = c.steel(a, b, h, w, along="u", colour=tc.STEEL * 0.92)
    # the cavity, a painted stripe and a number in it
    cavity = band(a, 0.20, 0.88, 0.03) * band(b, 0.26, 0.80, 0.04)
    col = mix(col, tc.STEEL_DARK * 0.85, 0.85 * cavity)
    col = mix(col, tc.RED, 0.9 * band(b, 0.44, 0.58, 0.02) * band(a, 0.26, 0.60, 0.02))
    num = band(a, 0.68, 0.80, 0.01) * band(b, 0.36, 0.72, 0.02) * (1.0 - band(a, 0.715, 0.765, 0.01) * band(b, 0.44, 0.64, 0.02))
    col = mix(col, tc.WHITE, 0.85 * num)
    return mix(col, tc.RUST, 0.22 * (c.smooth(h, w, 10, 14) > 0.5))


def edge(a, b, h, w):
    col = c.steel(a, b, h, w, along="v")
    return mix(col, tc.STEEL_DARK, 0.5 * (c.smooth(h, w, 20, 8) > 0.4))    # scuffed on the ground


c.paint("grip", grip)
c.paint("shaft", shaft)
c.paint("hosel", hosel)
c.paint("face", face)
c.paint("back", back)
c.paint("edge", edge)
c.paint("tape", lambda a, b, h, w: c.duct(a, b, h, w, across="b"))
c.paint("tape_edge", c.tape_edge)
c.paint("end", lambda a, b, h, w: RUBBER * (1.0 - 0.3 * band(np.sqrt((a - 0.5) ** 2 + (b - 0.5) ** 2), 0.0, 0.12, 0.04))[..., None])
c.save(os.path.join(HERE, bi.TEXTURE), empty=tc.STEEL * 0.8)
