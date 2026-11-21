"""Paint the doorknob cudgel's texture: DoorknobCudgel.png, 128x128.

  python make_texture.py

The layout and measurements come from build_doorknobcudgel.py; the materials from
../texture_common.py. The brass is vanilla's doorknob's.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_doorknobcudgel as dc  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(dc.SIZE, dc.RECTS, seed=1996)
BRASS = np.array([196, 170, 104]) / 255.0
BRASS_PALE = np.array([240, 228, 176]) / 255.0
BRASS_DARK = np.array([112, 90, 44]) / 255.0


# The club: once round it across the strip, the pommel at the top
def core(a, b, h, w):
    y = dc.CORE_Y0 + b * (dc.CORE_Y1 - dc.CORE_Y0)
    col = tc.WOOD * (1.0 + 0.08 * c.grain(h, w, "v") + 0.04 * c.smooth(h, w, 40, 4))[..., None]
    grip = band(y, dc.GRIP_Y0, dc.GRIP_Y1, 0.025)
    col = mix(col, tc.WOOD * 0.62, 0.65 * grip * (0.7 + 0.3 * c.smooth(h, w, 30, 5)))
    for gy in (-0.022, -0.012, 0.158):                               # turned grooves
        col = mix(col, tc.WOOD * 0.45, band(y, gy - 0.0022, gy + 0.0022, 0.0012))
    # the head: knocks, and a dark ring where each rose plate has bitten in
    col = mix(col, tc.WOOD * 0.70, 0.45 * band(y, 0.172, 0.33, 0.01) * (c.smooth(h, w, 50, 8) > 0.25))
    col = mix(col, tc.WOOD * 0.50, 0.6 * band(np.abs(y - dc.KNOB_Y), 0.017, 0.024, 0.003))
    face = (a * dc.N) % 1.0
    return col * (1.0 - 0.12 * np.abs(2.0 * face - 1.0) ** 2)[..., None]


# A knob: once round across, the rose plate at the top, the crown at the bottom
def brass(a, b, h, w):
    out = dc.KNOB_OUT0 + b * (dc.KNOB_OUT1 - dc.KNOB_OUT0) - dc.FLAT
    wave = 0.5 + 0.5 * np.cos(2.0 * np.pi * (a * 2.0 - 0.15))
    col = mix(BRASS_DARK, BRASS, np.clip(wave * 1.6, 0, 1))
    col = mix(col, BRASS_PALE, np.clip((wave - 0.74) / 0.26, 0, 1) ** 1.5)
    col = mix(col, BRASS_DARK * 0.7, 0.8 * band(out, 0.0055, 0.016, 0.002))       # the neck, in shadow
    col = mix(col, BRASS_DARK, 0.5 * band(out, 0.0035, 0.0048, 0.0006))           # the rose's edge
    col = mix(col, BRASS_PALE, 0.35 * band(out, 0.028, 0.038, 0.004))             # the knob's widest
    return mix(col, BRASS_DARK, 0.30 * (c.smooth(h, w, 22, 22) > 0.55))           # tarnish, dents


def crown(a, b, h, w):
    r = np.sqrt((a - 0.5) ** 2 + (b - 0.5) ** 2) * 2.0
    col = mix(BRASS_PALE, BRASS, np.clip(r / 0.8, 0, 1))
    col = mix(col, BRASS_DARK, 0.7 * band(r, 0.28, 0.36, 0.03))                   # a turned ring
    return mix(col, BRASS_DARK * 0.6, band(r, 0.0, 0.10, 0.03) * 0.8)             # the set screw


c.paint("core", core)
c.paint("brass", brass)
c.paint("crown", crown)
c.paint("end", c.end_grain)
c.save(os.path.join(HERE, dc.TEXTURE))
