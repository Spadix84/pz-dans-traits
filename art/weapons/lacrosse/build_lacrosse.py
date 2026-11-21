"""Build the loaded lacrosse stick: a padlock tied into the pocket of a lacrosse stick.

  python make_texture.py
  blender --background --factory-startup --python build_lacrosse.py -- [--game <the game's media folder>]

Writes LoadedLacrosseStick.X, loadedlacrossestick.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y along the stick away from the
hand, the grip at the origin, the striking side towards -Z. Sizes and colours from
vanilla's lacrosse stick (y 0 to 0.667, a head 0.13 across; a wooden shaft, a dark grey
head, a grey net).

The head lies across the swing (wide in X) with its pocket hanging towards -Z, so the
weight in the pocket is what arrives first:
  shaft   wood, six-sided
  throat  where the head's plastic takes the shaft
  hoop    the head's frame: a teardrop, deeper than it is thick
  net     the pocket, a shallow bowl under the hoop, seen from both sides
  lock    a padlock lying in the pocket, its shackle towards the scoop
  straps  two turns of tape crossed over the open face and down the sidewalls

No Blender imports at the top, so make_texture.py can read the layout.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "LoadedLacrosseStick"
TEXTURE = NAME + ".png"
SIZE = 256

RECTS = {
    "shaft":     (0, 0, 36, 256),       # once round the shaft across, butt at the top
    "hoop":      (40, 0, 64, 256),      # round the frame across, along it down (throat to throat)
    "net":       (68, 0, 196, 160),     # looking into the pocket: the scoop at the top
    "lock":      (200, 0, 252, 44),     # the padlock's face
    "lock_side": (200, 48, 252, 60),
    "shackle":   (200, 64, 252, 76),
    "strap":     (200, 80, 252, 96),    # tape: along the strap across
    "throat":    (68, 164, 132, 196),   # once round across, the shaft's end at the top
    "end":       (200, 100, 220, 120),  # end grain
}

SHAFT_Y0, SHAFT_Y1 = -0.030, 0.440
SHAFT_R, SHAFT_N = 0.0105, 6
GRIP_Y0, GRIP_Y1 = -0.020, 0.140                  # darkened by hands (painted)

# the throat: (y, half across x, half deep z)
THROAT = [(0.425, 0.0125, 0.0125), (0.448, 0.0165, 0.0100), (0.462, 0.0150, 0.0085)]

# the hoop's middle line, the right-hand half from the throat round to the scoop (x, y)
HALF = [(0.0135, 0.455), (0.0210, 0.490), (0.0380, 0.535), (0.0540, 0.580), (0.0605, 0.620),
        (0.0500, 0.652), (0.0270, 0.667)]
SCOOP = (0.0, 0.671)
HOOP_W, HOOP_D = 0.0042, 0.0085                  # half its thickness in the hoop's plane; half its depth
NET_Y0, NET_Y1 = 0.445, 0.675                     # what the net's rectangle covers
NET_X = 0.068
POCKET = (0.0, 0.572)                             # the pocket's middle
# rings of the bowl: (how far out from the middle, 1 = the hoop; z)
BOWL = [(1.00, -0.0060), (0.74, -0.0350), (0.38, -0.0530)]

LOCK_Y0, LOCK_Y1, LOCK_HX = 0.548, 0.584, 0.0200   # the body
LOCK_Z0, LOCK_Z1 = -0.0420, -0.0240
SHACKLE = [(-0.0125, 0.584), (-0.0125, 0.604), (-0.0060, 0.6150), (0.0060, 0.6150), (0.0125, 0.604), (0.0125, 0.584)]
SHACKLE_R = 0.0036
SHACKLE_Z = -0.0330

STRAP_Z, STRAP_HW = 0.0098, 0.0050               # over the hoop's open edge; half the tape's width
STRAPS = [((-0.0450, 0.5560), (0.0585, 0.6080)), ((0.0450, 0.5560), (-0.0585, 0.6080))]
STRAP_DROP = -0.0100                              # how far down the sidewall the tape goes
STRAP_OUT = 0.0062                                # from the hoop's middle line out past its outer face


def hoop_line():
    """The hoop's whole middle line, throat to throat, left side first."""
    left = [(-x, y) for x, y in HALF]
    return left + [SCOOP] + HALF[::-1]


def shaft_b(y):
    return (y - SHAFT_Y0) / (SHAFT_Y1 - SHAFT_Y0)


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

    # The shaft
    ys = [SHAFT_Y0, SHAFT_Y1]
    rings = [wc.ring((0, y, 0), X, Z, SHAFT_R, SHAFT_R, SHAFT_N) for y in ys]
    end = at.mapper(RECTS["end"])
    m.loft(rings, [shaft_b(y) for y in ys], at.mapper(RECTS["shaft"]), caps=(end, None))

    # The throat
    rings = [wc.ring((0, y, 0), X, Z, rx, rz, 6) for y, rx, rz in THROAT]
    span = THROAT[-1][0] - THROAT[0][0]
    plain = at.mapper(RECTS["throat"], a_range=(0.1, 0.3), b_range=(0.1, 0.3))
    m.loft(rings, [(y - THROAT[0][0]) / span for y, _, _ in THROAT], at.mapper(RECTS["throat"]), caps=(plain, plain))

    # The hoop: a four-sided rail along the line, standing on its edge
    line = hoop_line()
    n = len(line)
    rings, bs, run = [], [], 0.0
    for i, (x, y) in enumerate(line):
        a, b = line[max(i - 1, 0)], line[min(i + 1, n - 1)]
        t = wc.unit((b[0] - a[0], b[1] - a[1], 0.0))
        out = (t[1], -t[0], 0.0)                 # across the rail, in the hoop's plane
        if i:
            run += math.hypot(x - line[i - 1][0], y - line[i - 1][1])
        rings.append([wc.add((x, y, 0.0), wc.add(wc.scale(out, sx * HOOP_W), wc.scale(Z, sz * HOOP_D)))
                      for sx, sz in ((1, 1), (-1, 1), (-1, -1), (1, -1))])
        bs.append(run)
    m.loft(rings, [b / run for b in bs], at.mapper(RECTS["hoop"]), caps=(plain, plain))

    # The pocket: rings shrinking towards its middle and dropping, a flat bottom
    net = at.mapper(RECTS["net"])

    def looking_in(p):
        return net(0.5 + 0.5 * p[0] / NET_X, (NET_Y1 - p[1]) / (NET_Y1 - NET_Y0))

    rim = line + [(0.0, HALF[0][1] - 0.004)]      # closed across the throat
    bowl = [[(POCKET[0] + f * (x - POCKET[0]), POCKET[1] + f * (y - POCKET[1]), z) for x, y in rim] for f, z in BOWL]
    above = (POCKET[0], POCKET[1], 0.08)
    for i in range(len(bowl) - 1):
        m.band(bowl[i], bowl[i + 1], looking_in, lambda c: wc.sub(c, above))
        inner = [[wc.add(p, (0.0, 0.0, 0.0016)) for p in r] for r in (bowl[i], bowl[i + 1])]
        m.band(inner[0], inner[1], looking_in, lambda c: wc.sub(above, c))
    m.fan(bowl[-1], looking_in, (0, 0, -1))
    m.fan([wc.add(p, (0.0, 0.0, 0.0016)) for p in bowl[-1]], looking_in, Z)

    # The padlock
    face, side = at.mapper(RECTS["lock"]), at.mapper(RECTS["lock_side"], along="u")
    m.box(-LOCK_HX, LOCK_HX, LOCK_Y0, LOCK_Y1, LOCK_Z0, LOCK_Z1,
          {"+z": face, "-z": face, "sides": side, "ends": at.mapper(RECTS["lock_side"])})
    rings = []
    for i, (x, y) in enumerate(SHACKLE):
        a, b = SHACKLE[max(i - 1, 0)], SHACKLE[min(i + 1, len(SHACKLE) - 1)]
        t = wc.unit((b[0] - a[0], b[1] - a[1], 0.0))
        rings.append(wc.ring((x, y, SHACKLE_Z), (t[1], -t[0], 0.0), Z, SHACKLE_R, SHACKLE_R, 4, turn=0.125))
    m.loft(rings, [i / (len(SHACKLE) - 1.0) for i in range(len(SHACKLE))], at.mapper(RECTS["shackle"], along="u"))

    # The straps: across the open face, then down the outside of each sidewall
    strap = at.mapper(RECTS["strap"], along="u")
    for k, ((x0, y0), (x1, y1)) in enumerate(STRAPS):
        d = wc.unit((x1 - x0, y1 - y0, 0.0))
        # out to the sidewalls' outer faces, and the second strap lying over the first
        x0, y0, x1, y1 = x0 - d[0] * STRAP_OUT, y0 - d[1] * STRAP_OUT, x1 + d[0] * STRAP_OUT, y1 + d[1] * STRAP_OUT
        top = STRAP_Z + k * 0.0020
        w = (-d[1] * STRAP_HW, d[0] * STRAP_HW, 0.0)

        def edge(x, y, z):
            return [wc.add((x, y, z), w), wc.sub((x, y, z), w)]

        stations = [edge(x0, y0, STRAP_DROP), edge(x0, y0, top), edge(x1, y1, top), edge(x1, y1, STRAP_DROP)]
        outs = [(-d[0], -d[1], 0.0), Z, d]
        for j in range(3):
            pts = [stations[j][0], stations[j][1], stations[j + 1][1], stations[j + 1][0]]
            b0, b1 = (0.0, 0.14, 0.86, 1.0)[j], (0.0, 0.14, 0.86, 1.0)[j + 1]
            m.plate(pts, [strap(0.0, b0), strap(1.0, b0), strap(1.0, b1), strap(0.0, b1)], outs[j], thick=0.0016)
    return m


def main():
    mid, head = (0.0, 0.32, 0.0), (0.0, 0.56, -0.01)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.25), (0, 0, 1), 0.78, (1800, 700)),
        ("preview_open.png", head, (0.25, 0.1, 1), (0, 1, 0), 0.30, (1300, 1300)),
        ("preview_under.png", head, (0.3, 0.2, -1), (0, 1, 0), 0.30, (1300, 1300)),
        ("preview_head_34.png", head, (0.7, -0.5, 0.6), (0, 0, 1), 0.32, (1500, 1200)),
        ("preview_edge.png", head, (1, 0.1, 0.1), (0, 0, 1), 0.30, (1500, 900)),
    ]
    compare = ([("2handed", "LaCrosseStick", (-0.17, 0.0, 0.0), 0.0),
                ("2handed", "HockeyStick", (0.17, 0.0, 0.0), 0.0)],
               ("preview_compare.png", (0.0, 0.32, 0.0), (0.2, 0, 1), (0, 1, 0), 0.80, (1500, 1700)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
