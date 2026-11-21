"""Build the bundled irons: three golf clubs bound together, heads splayed.

  python make_texture.py
  blender --background --factory-startup --python build_bundledirons.py -- [--game <the game's media folder>]

Writes BundledIrons.X, bundledirons.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y along the clubs away from the
hand, the grip at the origin, the heads towards -Z. Sizes and colours from vanilla's golf
club (y 0 to 0.571, a head 0.067 long; grey steel, a dark grip).

  clubs   three, their grips side by side in a triangle: a rubber grip, a thin steel
          shaft, a hosel and an iron's head. The first is the longest, its head straight
          towards -Z; the other two are a little shorter each and turned out to either
          side, so the heads stand like a claw
  tape    three turns of duct tape: over the tops of the grips, halfway, under the heads

No Blender imports at the top, so make_texture.py can read the layout.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "BundledIrons"
TEXTURE = NAME + ".png"
SIZE = 256

RECTS = {
    "grip":      (0, 0, 40, 128),       # once round across, butt at the top
    "shaft":     (44, 0, 64, 256),      # once round across, the grip's end at the top
    "hosel":     (68, 0, 100, 48),
    "face":      (104, 0, 200, 64),     # the striking face: heel left, the top line up, the sole down
    "back":      (104, 68, 200, 132),   # the cavity back, the same way round
    "edge":      (204, 0, 236, 64),     # sole, toe and top line
    "tape":      (104, 136, 232, 168),
    "tape_edge": (204, 68, 236, 80),
    "end":       (204, 84, 224, 104),   # a grip's butt cap
}

GRIP_Y0, GRIP_Y1 = -0.030, 0.135
GRIP_R0, GRIP_R1 = 0.0078, 0.0062
SHAFT_R0, SHAFT_R1 = 0.0036, 0.0030
HOSEL_R = 0.0052
OFF = 0.0090                                      # each club's middle, out from the bundle's
# (which way out from the bundle's middle, in turns; the far end of its head; its head turned, in degrees)
CLUBS = [(-0.25, 0.565, 0.0), (0.25 + 1.0 / 6.0, 0.540, 38.0), (0.25 - 1.0 / 6.0, 0.515, -38.0)]
# an iron's head, from the shaft's line: (towards the toe, back from the sole, half thickness).
# The sole is not square to the shaft (a club's lie): the toe is the far corner.
HEAD = [(-0.006, 0.020, 0.0080), (0.054, 0.000, 0.0085), (0.067, 0.027, 0.0028), (0.004, 0.039, 0.0034)]
HEAD_S0, HEAD_S1, HEAD_DEPTH = -0.008, 0.069, 0.041   # what the face's rectangle covers
HOSEL_BACK = (0.074, 0.028)                       # the hosel: from and to, back from the sole

# (y0, y1, out over a club, in between two)
TAPE_BANDS = [(0.118, 0.146, 0.0176, 0.0118), (0.290, 0.315, 0.0140, 0.0086), (0.425, 0.450, 0.0138, 0.0084)]


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    Y = (0, 1, 0)
    grip, shaft, hosel = at.mapper(RECTS["grip"]), at.mapper(RECTS["shaft"]), at.mapper(RECTS["hosel"])
    face, back, edge = at.mapper(RECTS["face"]), at.mapper(RECTS["back"]), at.mapper(RECTS["edge"])
    end = at.mapper(RECTS["end"])

    for turn, y_end, twist in CLUBS:
        t = 2.0 * math.pi * turn
        mid = (OFF * math.cos(t), 0.0, OFF * math.sin(t))
        w = math.radians(twist)
        toe = (-math.sin(w), 0.0, -math.cos(w))          # the way the head points
        side = (math.cos(w), 0.0, -math.sin(w))          # the way its face looks

        def disc(y, r, n):
            return wc.ring(wc.add(mid, (0.0, y, 0.0)), (1, 0, 0), (0, 0, 1), r, r, n)

        m.loft([disc(GRIP_Y0, GRIP_R0, 5), disc(GRIP_Y1, GRIP_R1, 5)], [0.0, 1.0], grip, caps=(end, end))
        y_shaft = y_end - HOSEL_BACK[1]
        m.loft([disc(GRIP_Y1, SHAFT_R0, 4), disc(y_shaft, SHAFT_R1, 4)],
               [0.0, (y_shaft - GRIP_Y1) / (0.565 - GRIP_Y1)], shaft)
        plain = at.mapper(RECTS["hosel"], a_range=(0.2, 0.5), b_range=(0.1, 0.3))
        m.loft([disc(y_end - HOSEL_BACK[0], HOSEL_R * 0.8, 5), disc(y_end - HOSEL_BACK[0] + 0.008, HOSEL_R, 5),
                disc(y_end - HOSEL_BACK[1], HOSEL_R, 5)], [0.0, 0.2, 1.0], hosel, caps=(plain, plain))

        # the head: a wedge, thick at the sole and thin at the top line
        def corner(s, backoff, half, sign):
            p = wc.add(mid, wc.add(wc.scale(toe, s), (0.0, y_end - backoff, 0.0)))
            return wc.add(p, wc.scale(side, sign * half))

        def head_uv(f, s, backoff):
            return f((s - HEAD_S0) / (HEAD_S1 - HEAD_S0), 1.0 - backoff / HEAD_DEPTH)

        front = [corner(s, b, h, 1.0) for s, b, h in HEAD]
        rear = [corner(s, b, h, -1.0) for s, b, h in HEAD]
        m.face(front, [head_uv(face, s, b) for s, b, _ in HEAD], side)
        m.face(rear, [head_uv(back, s, b) for s, b, _ in HEAD], wc.scale(side, -1.0))
        middle = wc.centre(front + rear)
        for k in range(4):
            k2 = (k + 1) % 4
            pts = [front[k], front[k2], rear[k2], rear[k]]
            m.face(pts, [edge(0.0, k / 4.0), edge(0.0, (k + 1) / 4.0), edge(1.0, (k + 1) / 4.0), edge(1.0, k / 4.0)],
                   wc.sub(wc.centre(pts), middle))

    # Tape round all three
    tape, tape_edge = at.mapper(RECTS["tape"]), at.mapper(RECTS["tape_edge"])
    for y0, y1, r_out, r_in in TAPE_BANDS:
        rings = []
        for y in (y0, y1):
            ring = []
            for k in range(6):
                t = 2.0 * math.pi * (-0.25 + k / 6.0)
                r = r_out if k % 2 == 0 else r_in
                ring.append((r * math.cos(t), y, r * math.sin(t)))
            rings.append(ring)
        m.loft(rings, [0.0, 1.0], tape, caps=(tape_edge, tape_edge))
    return m


def main():
    mid, head = (0.0, 0.27, -0.01), (0.0, 0.52, -0.025)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.15), (0, 0, 1), 0.72, (1800, 560)),
        ("preview_head.png", head, (1, 0.1, 0.1), (0, 0, 1), 0.26, (1500, 1000)),
        ("preview_head_34.png", head, (0.7, 0.55, -0.45), (0, 0, 1), 0.26, (1500, 1100)),
        ("preview_back.png", head, (-0.7, 0.4, 0.5), (0, 0, 1), 0.26, (1500, 1100)),
        ("preview_end.png", head, (0.1, 1, -0.2), (0, 0, 1), 0.22, (1300, 1100)),
        ("preview_grip.png", (0.0, 0.07, 0.0), (0.8, -0.5, 0.4), (0, 0, 1), 0.30, (1500, 900)),
    ]
    compare = ([("1handed", "GolfClub", (0.0, 0.0, 0.14), 0.0),
                ("2handed", "TableLeg", (0.0, 0.0, -0.18), 0.0)],
               ("preview_compare.png", (0.0, 0.27, 0.0), (1, 0, 0), (0, 0, 1), 0.74, (1800, 1100)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
