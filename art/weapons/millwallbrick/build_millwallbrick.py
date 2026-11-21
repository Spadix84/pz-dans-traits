"""Build the Millwall brick: newspapers folded lengthways into a tight strip, doubled
over, and bound with string. The fold is the end that hits.

  python make_texture.py
  blender --background --factory-startup --python build_millwallbrick.py -- [--game <the game's media folder>]

Writes MillwallBrick.X, millwallbrick.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y away from the hand, the grip at
the origin. The two halves of the doubled strip lie one on the other in Z, so the brick
is deeper that way than it is wide. Sizes from vanilla's rolling pin (0.32 long, 0.027
radius): the brick is shorter and about as thick.

The parts, from the hand out:
  ends    the two cut ends of the strip, side by side: page edges
  body    eight-sided, a waist where each string bites
  string  two bindings, a few turns each
  fold    the doubled end, rounded over

No Blender imports at the top, so make_texture.py can read the layout.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "MillwallBrick"
TEXTURE = NAME + ".png"
SIZE = 128

RECTS = {
    "paper":  (0, 0, 88, 128),      # once round the brick across, the hand's end at the top, the fold at the bottom
    "edges":  (92, 0, 126, 34),     # the cut ends, looking at them
    "string": (92, 38, 126, 52),    # a binding, once round across
}

N = 8
HX, HZ = 0.0185, 0.0290                         # half its width, half its depth
Y0, Y1 = -0.062, 0.176                          # the cut ends; where the fold's curve ends
BIND = [(-0.012, 0.0), (0.118, 0.130)]          # the two strings
BITE = 0.92                                     # how far a string squeezes the paper
# (y, how full) along the body and round the fold
BODY = [(Y0, 0.96), (BIND[0][0] - 0.010, 1.0), (BIND[0][0], BITE), (BIND[0][1], BITE), (BIND[0][1] + 0.010, 1.0),
        (BIND[1][0] - 0.010, 1.0), (BIND[1][0], BITE), (BIND[1][1], BITE), (BIND[1][1] + 0.010, 1.0),
        (0.156, 0.98), (0.168, 0.80), (Y1, 0.45)]
STRING_OUT = 0.0018                             # how far the string stands off the squeezed paper


def paper_b(y):
    return (y - Y0) / (Y1 - Y0)


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    X, Z = (1, 0, 0), (0, 0, 1)

    # the fold's last ring is squeezed in depth only: the strip is as wide there as anywhere
    def ring_at(y, f):
        fx = 1.0 if y > 0.150 else f
        return wc.ring((0, y, 0), X, Z, HX * fx, HZ * f, N, turn=0.0625)

    rings = [ring_at(y, f) for y, f in BODY]
    edges, paper = at.mapper(RECTS["edges"]), at.mapper(RECTS["paper"])
    crease = at.mapper(RECTS["paper"], a_range=(0.76, 0.98), b_range=(0.955, 0.995))   # a plain, grubby patch
    m.loft(rings, [paper_b(y) for y, _ in BODY], paper, caps=(edges, crease))

    string = at.mapper(RECTS["string"])
    for y0, y1 in BIND:
        rx, rz = HX * BITE + STRING_OUT, HZ * BITE + STRING_OUT
        rings = [wc.ring((0, y, 0), X, Z, rx, rz, N, turn=0.0625) for y in (y0, y1)]
        m.loft(rings, [0.0, 1.0], string, caps=(string, string))
    return m


def main():
    mid = (0.0, 0.057, 0.0)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.25), (0, 0, 1), 0.36, (1700, 700)),
        ("preview_34.png", mid, (0.7, 0.55, 0.45), (0, 0, 1), 0.34, (1600, 1100)),
        ("preview_ends.png", mid, (0.5, -0.8, 0.35), (0, 0, 1), 0.30, (1400, 1100)),
        ("preview_top.png", mid, (0.1, 0, 1), (1, 0, 0), 0.36, (1700, 700)),
    ]
    compare = ([("1handed", "RollingPin", (0.0, 0.0, 0.12), 0.0),
                ("1handed", "Nightstick", (0.0, 0.0, -0.11), 0.0)],
               ("preview_compare.png", (0.0, 0.15, 0.0), (1, 0, 0), (0, 0, 1), 0.52, (1800, 1200)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
