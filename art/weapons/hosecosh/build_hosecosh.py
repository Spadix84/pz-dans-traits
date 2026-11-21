"""Build the hose cosh: a length of rubber hose packed with nails, both ends folded over
and bound with duct tape.

  python make_texture.py
  blender --background --factory-startup --python build_hosecosh.py -- [--game <the game's media folder>]

Writes HoseCosh.X, hosecosh.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y away from the hand, the grip at
the origin. Rubber sags, so the far end droops a little towards -Z (the way the swing
goes, as the lock in a sock's does). Sizes from vanilla's nightstick (0.41 long, 0.028
across).

The parts:
  hose   eight-sided, lumpy where the filling sits, drooping past the hand
  ends   each folded flat and wrapped: a band of duct tape and a pinched end

No Blender imports at the top, so make_texture.py can read the layout.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "HoseCosh"
TEXTURE = NAME + ".png"
SIZE = 128

RECTS = {
    "hose":      (0, 0, 48, 128),     # once round the hose across, the hand's end at the top
    "tape":      (52, 0, 116, 36),    # a band, once round across
    "tape_edge": (52, 40, 84, 52),
    "pinch":     (88, 40, 112, 64),   # a folded end, taped over
}

N = 8
Y0, Y1 = -0.050, 0.330
R = 0.0135
# (y, how fat): the filling shows as lumps
LUMPS = [(-0.050, 0.90), (-0.020, 1.00), (0.030, 1.06), (0.075, 0.98), (0.120, 1.10), (0.165, 1.02),
         (0.210, 1.12), (0.255, 1.04), (0.295, 1.10), (0.330, 0.92)]
SAG_FROM, SAG = 0.090, 0.030                    # past here it droops, this far at the tip
TAPE_R = 0.0162
TAPE_BANDS = [(-0.048, -0.018), (0.298, 0.328)]
PINCH = 0.014                                   # how far a folded end runs past the tape


def sag(y):
    t = max(0.0, (y - SAG_FROM) / (Y1 - SAG_FROM))
    return -SAG * t * t


def hose_b(y):
    return (y - Y0) / (Y1 - Y0)


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    X, Z = (1, 0, 0), (0, 0, 1)

    rings = [wc.ring((0, y, sag(y)), X, Z, R * f, R * f, N) for y, f in LUMPS]
    m.loft(rings, [hose_b(y) for y, _ in LUMPS], at.mapper(RECTS["hose"]))

    tape, edge, pinch = at.mapper(RECTS["tape"]), at.mapper(RECTS["tape_edge"]), at.mapper(RECTS["pinch"])
    for (y0, y1), out in zip(TAPE_BANDS, (-1.0, 1.0)):
        rings = [wc.ring((0, y, sag(y)), X, Z, TAPE_R, TAPE_R, N) for y in (y0, y1)]
        m.loft(rings, [0.0, 1.0], tape, caps=(edge, edge))
        # the folded end: from the band's outer end, flattened to a blunt wedge
        ya = y0 if out < 0 else y1
        yb = ya + out * PINCH
        wedge = [wc.ring((0, ya, sag(ya)), X, Z, TAPE_R * 0.96, TAPE_R * 0.96, N),
                 wc.ring((0, yb, sag(yb)), X, Z, TAPE_R * 1.05, TAPE_R * 0.42, N)]
        m.loft(wedge, [0.0, 0.55], pinch, caps=(None, pinch))
    return m


def main():
    mid = (0.0, 0.14, -0.01)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.2), (0, 0, 1), 0.50, (1800, 620)),
        ("preview_34.png", mid, (0.7, 0.5, 0.45), (0, 0, 1), 0.46, (1700, 1000)),
        ("preview_tip.png", (0.0, 0.29, -0.02), (0.8, 0.5, 0.3), (0, 0, 1), 0.18, (1300, 1000)),
        ("preview_top.png", mid, (0.1, 0, 1), (1, 0, 0), 0.50, (1800, 620)),
    ]
    compare = ([("1handed", "Nightstick", (0.0, 0.0, 0.12), 0.0),
                ("1handed", "LeadPipe", (0.0, 0.0, -0.12), 0.0)],
               ("preview_compare.png", (0.0, 0.15, 0.0), (1, 0, 0), (0, 0, 1), 0.52, (1800, 1200)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
