"""Build the doorknob cudgel: a turned wooden club with a door's two brass knobs screwed
on through its head, one each side.

  python make_texture.py
  blender --background --factory-startup --python build_doorknobcudgel.py -- [--game <the game's media folder>]

Writes DoorknobCudgel.X, doorknobcudgel.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y away from the hand, the grip at
the origin. The knobs stand out towards -Z and +Z, so one of them leads the swing (-Z is
where a blade's edge would be). Sizes from vanilla's rolling pin (0.32 long, 0.027
radius) and lead pipe (0.39 long).

The parts, from the hand out:
  core   a turned club, six-sided: a pommel, a slim grip, a thicker head (the cutlery
         mace's, a little shorter)
  knobs  each a rose plate flat on the head, a neck, and the knob

No Blender imports at the top, so make_texture.py can read the layout.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "DoorknobCudgel"
TEXTURE = NAME + ".png"
SIZE = 128

RECTS = {
    "core":  (0, 0, 32, 128),      # once round the club across, the pommel at the top
    "brass": (36, 0, 100, 72),     # a knob: once round across, the rose at the top, the crown at the bottom
    "crown": (104, 0, 126, 22),    # the knob's flat end, looking at it
    "end":   (104, 26, 124, 46),   # end grain
}

N = 6
CORE = [(-0.030, 0.0155), (-0.018, 0.0135), (0.150, 0.0125), (0.172, 0.0195), (0.306, 0.0210), (0.318, 0.0160)]
CORE_Y0, CORE_Y1 = CORE[0][0], CORE[-1][0]
GRIP_Y0, GRIP_Y1 = -0.015, 0.140                # darkened by hands (painted)

KNOB_N = 8
KNOB_Y = 0.262                                  # where the spindle goes through
FLAT = 0.0210 * math.cos(math.pi / N)           # the head's flat faces, from the axis
# (out from the axis, radius): the rose, its bevel, the neck, the knob, its crown
KNOB = [(FLAT - 0.001, 0.0195), (FLAT + 0.004, 0.0195), (FLAT + 0.006, 0.0120), (FLAT + 0.007, 0.0075),
        (FLAT + 0.015, 0.0075), (FLAT + 0.019, 0.0165), (FLAT + 0.027, 0.0240), (FLAT + 0.037, 0.0250),
        (FLAT + 0.045, 0.0200), (FLAT + 0.049, 0.0115)]
KNOB_OUT0, KNOB_OUT1 = KNOB[0][0], KNOB[-1][0]


def core_b(y):
    return (y - CORE_Y0) / (CORE_Y1 - CORE_Y0)


def knob_b(out):
    return (out - KNOB_OUT0) / (KNOB_OUT1 - KNOB_OUT0)


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

    # The club
    rings = [wc.ring((0, y, 0), X, Z, r, r, N) for y, r in CORE]
    end = at.mapper(RECTS["end"])
    m.loft(rings, [core_b(y) for y, _ in CORE], at.mapper(RECTS["core"]), caps=(end, end))

    # The knobs
    brass, crown = at.mapper(RECTS["brass"]), at.mapper(RECTS["crown"])
    for s in (1.0, -1.0):
        rings = [wc.ring((0, KNOB_Y, s * out), X, Y, r, r, KNOB_N) for out, r in KNOB]
        m.loft(rings, [knob_b(out) for out, _ in KNOB], brass, caps=(crown, crown))   # the rose overhangs the flat: its underside shows
    return m


def main():
    mid, head = (0.0, 0.145, 0.0), (0.0, 0.255, 0.0)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.25), (0, 0, 1), 0.50, (1800, 700)),
        ("preview_head.png", head, (1, 0.1, 0.25), (0, 0, 1), 0.26, (1500, 1000)),
        ("preview_head_34.png", head, (0.7, 0.6, 0.4), (0, 0, 1), 0.26, (1500, 1100)),
        ("preview_top.png", head, (0.1, 0.1, 1), (0, 1, 0), 0.26, (1100, 1100)),
    ]
    compare = ([("1handed", "RollingPin", (0.0, 0.0, 0.16), 0.0),
                ("1handed", "LeadPipe", (0.0, 0.0, -0.14), 0.0)],
               ("preview_compare.png", (0.0, 0.15, 0.0), (1, 0, 0), (0, 0, 1), 0.52, (1800, 1300)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
