"""Paint the trophy maul's texture: TrophyMaul.png, 256x256.

  python make_texture.py

The layout and measurements come from build_trophymaul.py; the materials from
../texture_common.py. The gold and the dark base are vanilla's trophy's colours.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_trophymaul as tm  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(tm.SIZE, tm.RECTS, seed=1994)
GOLD = np.array([214, 178, 72]) / 255.0
GOLD_PALE = np.array([246, 232, 160]) / 255.0
GOLD_DARK = np.array([128, 98, 30]) / 255.0
BRASS = np.array([190, 164, 100]) / 255.0
WHITE = np.array([1.0, 1.0, 1.0])


def pole(a, b, h, w):
    y = tm.POLE_Y0 + b * (tm.POLE_Y1 - tm.POLE_Y0)
    col = tc.WOOD * (1.0 + 0.08 * c.grain(h, w, "v") + 0.04 * c.smooth(h, w, 40, 4))[..., None]
    grip = band(y, tm.GRIP_Y0, tm.GRIP_Y1, 0.03)
    col = mix(col, tc.WOOD * 0.62, 0.6 * grip * (0.7 + 0.3 * c.smooth(h, w, 30, 5)))
    # rubbed dark where the binding has worked against it
    col = mix(col, tc.WOOD * 0.6, 0.5 * band(y, tm.TY - 0.05, tm.TY + 0.05, 0.02))
    face = (a * tm.POLE_N) % 1.0
    return col * (1.0 - 0.12 * np.abs(2.0 * face - 1.0) ** 2)[..., None]


def gold_metal(a, h, w, turns=2.0):
    """Polished gold round a turned shape: `turns` bright streaks to a turn, dark between."""
    wave = 0.5 + 0.5 * np.cos(2.0 * np.pi * (a * turns - 0.18))
    col = mix(GOLD_DARK, GOLD, np.clip(wave * 1.5, 0, 1))
    col = mix(col, GOLD_PALE, np.clip((wave - 0.72) / 0.28, 0, 1) ** 1.5)
    return col * (1.0 + 0.03 * c.smooth(h, w, 20, 20))[..., None]


def gold(a, b, h, w):
    z = tm.PROFILE[0][0] + b * (tm.RIM_Z - tm.PROFILE[0][0])
    col = gold_metal(a, h, w)
    # turned grooves either side of the knuckle, a dark throat under the cup
    for gz in (-0.018, 0.004, 0.015):
        col = mix(col, GOLD_DARK * 0.8, 0.8 * band(z, gz - 0.0016, gz + 0.0016, 0.001))
    col = mix(col, GOLD_DARK, 0.45 * band(z, 0.016, 0.034, 0.006))
    # an engraved band round the cup, and a bright lip
    col = mix(col, GOLD_DARK, 0.55 * band(z, 0.066, 0.0685, 0.0008))
    col = mix(col, GOLD_DARK, 0.55 * band(z, 0.082, 0.0845, 0.0008))
    col = mix(col, GOLD_PALE, 0.5 * band(z, 0.108, 0.125, 0.004))
    # dents and scuffs from being used as a hammer
    return mix(col, GOLD_DARK, 0.30 * (c.smooth(h, w, 26, 26) > 0.55))


def inside(a, b, h, w):
    r = np.sqrt((a - 0.5) ** 2 + (b - 0.5) ** 2) * 2.0           # 1 at the rim
    col = mix(GOLD_DARK * 0.45, GOLD_DARK, np.clip((r - 0.2) / 0.6, 0, 1))
    col = mix(col, GOLD, band(r, 0.86, 1.5, 0.03))                 # the lip
    return mix(col, GOLD_PALE, 0.7 * band(r, 0.93, 1.5, 0.03) * band(a + b, 0.2, 0.9, 0.2))


def ear(a, b, h, w):
    col = mix(GOLD, GOLD_PALE, 0.5 * band(a + 0.4 * b, 0.35, 0.6, 0.12))
    return mix(col, GOLD_DARK, 0.35 * (c.smooth(h, w, 10, 6) > 0.5))


def base(a, b, h, w):
    col = c.wood(a, b, h, w, colour=tc.WALNUT, along="u")
    col = mix(col, tc.WALNUT * 0.55, band(np.abs(b - 0.5), 0.44, 0.6, 0.03))     # shaded top and bottom edges
    return mix(col, tc.WOOD * 0.9, 0.35 * (c.smooth(h, w, 18, 30) > 0.62))       # chipped corners and knocks


def plaque(a, b, h, w):
    col = base(a, b, h, w)
    on = band(a, 0.24, 0.76, 0.02) * band(b, 0.22, 0.78, 0.03)
    plate = BRASS * (1.0 + 0.05 * c.grain(h, w, "u", fine=1.0, coarse=20.0))[..., None]
    plate = mix(plate, WHITE, 0.35 * band(a + b * 0.3, 0.42, 0.52, 0.04))
    # engraved lines: a name and a year nobody remembers
    for row, lo, hi in ((0.36, 0.34, 0.66), (0.50, 0.30, 0.70), (0.64, 0.42, 0.58)):
        plate = mix(plate, GOLD_DARK * 0.7, 0.8 * band(b, row - 0.03, row + 0.03, 0.012) * band(a, lo, hi, 0.01))
    return mix(col, plate, on)


def face(a, b, h, w):
    """The underside: green felt worn through to the wood where it has been hitting."""
    felt = np.array([40, 82, 58]) / 255.0 * (1.0 + 0.10 * c.smooth(h, w, 40, 40))[..., None]
    wood = c.wood(a, b, h, w, colour=tc.WALNUT)
    r = np.sqrt((a - 0.5) ** 2 + (b - 0.5) ** 2) * 2.0
    worn = np.clip((0.75 - r) / 0.35 + 0.5 * c.smooth(h, w, 9, 9), 0, 1)
    col = mix(felt, wood, worn)
    col = mix(col, np.array([70, 20, 18]) / 255.0, 0.45 * worn * (c.smooth(h, w, 7, 7) > 0.35))   # old blood
    return col * (1.0 - 0.25 * np.clip(r - 0.9, 0, 1))[..., None]


def tape(a, b, h, w):
    """Wound crosswise: the turns run on two diagonals."""
    col = c.duct(a, b, h, w, across="b")
    for slope in (1.6, -1.6):
        turn = ((a * 4.0 + b * slope) % 1.0)
        col = mix(col, tc.DUCT * 0.66, band(turn, 0.0, 0.07, 0.02))
        col = mix(col, tc.DUCT * 1.18, band(turn, 0.09, 0.16, 0.03))
    return col


c.paint("pole", pole)
c.paint("gold", gold)
c.paint("inside", inside)
c.paint("ear", ear)
c.paint("base", base)
c.paint("plaque", plaque)
c.paint("face", face)
c.paint("base_top", lambda a, b, h, w: c.wood(a, b, h, w, colour=tc.WALNUT * 0.9))
c.paint("tape", tape)
c.paint("tape_edge", c.tape_edge)
c.paint("end", c.end_grain)
c.save(os.path.join(HERE, tm.TEXTURE))
