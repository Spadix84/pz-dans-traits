"""Paint the Millwall brick's texture: MillwallBrick.png, 128x128.

  python make_texture.py

The layout and measurements come from build_millwallbrick.py. Newsprint as vanilla's
newspaper has it: off-white, columns of grey lines, a black headline and a picture.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import build_millwallbrick as mb  # noqa: E402
import texture_common as tc  # noqa: E402
from texture_common import band, mix  # noqa: E402

c = tc.Canvas(mb.SIZE, mb.RECTS, seed=1998)
PAPER = np.array([222, 216, 198]) / 255.0
INK = np.array([52, 50, 50]) / 255.0
STRING = np.array([176, 148, 98]) / 255.0


# Once round the brick across, the hand's end at the top and the fold at the bottom. The
# print runs along the brick (the paper was folded lengthways), in columns round it.
def paper(a, b, h, w):
    y = mb.Y0 + b * (mb.Y1 - mb.Y0)
    col = PAPER * (1.0 + 0.04 * c.smooth(h, w, 30, 20) + 0.03 * c.grain(h, w, "v", fine=1.0, coarse=10.0))[..., None]
    # columns of text: thin grey lines across each column, broken into words
    column = (a * 4.0) % 1.0
    in_column = band(column, 0.10, 0.90, 0.03)
    line = band(((b * 46.0) % 1.0), 0.25, 0.70, 0.12)
    words = (c.smooth(h, w, 46, 22) > -0.35).astype(np.float32)
    col = mix(col, INK * 1.6, 0.62 * in_column * line * words)
    # a headline across two columns, and a picture
    col = mix(col, INK, 0.9 * band(a, 0.04, 0.46, 0.01) * band(b, 0.30, 0.345, 0.006))
    photo = band(a, 0.555, 0.72, 0.006) * band(b, 0.52, 0.66, 0.006)
    col = mix(col, INK * (1.8 + 0.9 * c.smooth(h, w, 12, 10))[..., None], 0.85 * photo)
    # where the two halves of the doubled strip meet, on each side: a dark line
    seam = np.minimum(np.abs(a - 0.0), np.minimum(np.abs(a - 0.5), np.abs(a - 1.0)))
    col = mix(col, INK * 1.4, 0.75 * band(seam, 0.0, 0.012, 0.006) * band(y, mb.Y0 - 0.1, 0.150, 0.004))
    # squeezed and grubby under the strings, hand-dark at the grip, split and stained at the fold
    for y0, y1 in mb.BIND:
        col = mix(col, PAPER * 0.62, 0.5 * band(y, y0 - 0.006, y1 + 0.006, 0.004))
    col = mix(col, PAPER * 0.72, 0.45 * band(y, -0.045, 0.06, 0.02) * (0.6 + 0.4 * c.smooth(h, w, 14, 8)))
    col = mix(col, PAPER * 0.66, 0.5 * band(y, 0.150, 0.20, 0.012))
    return mix(col, np.array([96, 34, 30]) / 255.0, 0.40 * band(y, 0.140, 0.20, 0.014) * (c.smooth(h, w, 26, 12) > 0.30))


# The cut ends: two stacks of page edges, side by side in Z (down the image)
def edges(a, b, h, w):
    r = np.sqrt((a - 0.5) ** 2 + (b - 0.5) ** 2) * 2.0
    half = np.abs(((b * 2.0) % 1.0) - 0.5) * 2.0                   # 0 in the middle of each half
    col = PAPER * (0.88 - 0.20 * half ** 2)[..., None]
    pages = band(((a * 13.0) % 1.0), 0.0, 0.30, 0.08)
    col = mix(col, INK * 2.0, 0.45 * pages)
    col = mix(col, INK * 1.2, 0.8 * band(np.abs(b - 0.5), 0.0, 0.035, 0.015))      # between the two halves
    return col * (1.0 - 0.25 * np.clip(r - 0.75, 0, 1))[..., None]


# A binding: a few turns of string, once round across
def string(a, b, h, w):
    turn = np.abs(((b * 4.0) % 1.0) - 0.5) * 2.0
    col = STRING * (1.0 - 0.38 * turn ** 2)[..., None]
    twist = np.abs((((a * 30.0) + b * 4.0) % 1.0) - 0.5)
    return mix(col, STRING * 0.6, 0.5 * band(twist, 0.0, 0.14, 0.06))


c.paint("paper", paper)
c.paint("edges", edges)
c.paint("string", string)
c.save(os.path.join(HERE, mb.TEXTURE), empty=PAPER * 0.85)
