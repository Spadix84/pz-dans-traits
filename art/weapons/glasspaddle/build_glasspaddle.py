"""Build the glass-edged paddle: a canoe paddle with broken bottle glass stuck along both
edges of its blade.

  python make_texture.py
  blender --background --factory-startup --python build_glasspaddle.py -- [--game <the game's media folder>]

Writes GlassEdgedPaddle.X, glassedgedpaddle.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y along the paddle away from the
hand, the grip at the origin, the leading edge towards -Z. Sizes and colours from
vanilla's canoe paddle (y -0.055 to 0.637, a blade 0.122 across, orange varnished wood).
Vanilla's lies flat across the swing; this one is turned edge on, as a blade is, so the
glass arrives first.

  shaft   six-sided, with a palm grip across its butt
  blade   flat, widening from the throat and rounding in to the tip, thinned to its edges
  glass   five shards a side, set into the edge and pointing out, green, brown and clear
  tape    two turns round the blade over the shards' roots (the glue is painted)

No Blender imports at the top, so make_texture.py can read the layout.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "GlassEdgedPaddle"
TEXTURE = NAME + ".png"
SIZE = 256

RECTS = {
    "shaft":       (0, 0, 36, 256),       # once round the shaft across, butt at the top
    "blade":       (40, 0, 168, 200),     # one face: -Z edge left, the throat at the top
    "glass_green": (172, 0, 212, 40),     # a shard: its root at the top, its points at the bottom
    "glass_brown": (214, 0, 254, 40),
    "glass_clear": (172, 44, 212, 84),
    "grip":        (214, 44, 254, 108),   # the palm grip: once round across, end to end down
    "tape":        (40, 204, 168, 236),
    "tape_edge":   (172, 88, 204, 100),
    "end":         (172, 104, 192, 124),  # end grain
}

SHAFT_Y0, SHAFT_Y1 = -0.050, 0.340
SHAFT_R, SHAFT_N = 0.0110, 6
GRIP_Y = -0.054                                   # the palm grip's middle
GRIP_ZS = [(-0.0290, 0.55), (-0.0210, 1.0), (0.0210, 1.0), (0.0290, 0.55)]   # (z, how full)
GRIP_RX, GRIP_RY = 0.0085, 0.0110
HAND_Y0, HAND_Y1 = -0.020, 0.150                  # darkened by hands (painted)

# the blade: stations along it, half its width (z) and half its thickness (x) at each
BL_Y = [0.325, 0.365, 0.420, 0.490, 0.570, 0.615, 0.637]
BL_HW = [0.0120, 0.0300, 0.0500, 0.0610, 0.0590, 0.0440, 0.0220]
BL_HT = [0.0105, 0.0080, 0.0060, 0.0050, 0.0048, 0.0042, 0.0035]
BL_BEVEL = 0.0130                                 # the thinning, in from each edge
BL_Z = 0.068                                      # what the blade's rectangle covers: z -BL_Z..BL_Z, y BL_Y0..BL_Y1
BL_Y0, BL_Y1 = 0.320, 0.642

# shards: (y0, y1 along the edge, its points [(y, how far out past the edge)])
SHARDS = {
    -1: [(0.405, 0.445, [(0.432, 0.024)]),
         (0.450, 0.492, [(0.458, 0.018), (0.482, 0.030)]),
         (0.497, 0.535, [(0.520, 0.034)]),
         (0.540, 0.580, [(0.548, 0.026), (0.572, 0.016)]),
         (0.584, 0.618, [(0.604, 0.024)])],
    1: [(0.415, 0.452, [(0.428, 0.020), (0.446, 0.028)]),
        (0.458, 0.500, [(0.484, 0.032)]),
        (0.506, 0.544, [(0.514, 0.016), (0.534, 0.027)]),
        (0.549, 0.590, [(0.566, 0.030)]),
        (0.594, 0.622, [(0.606, 0.018)])],
}
SHARD_ROOT = 0.0080                               # how far in from the edge a shard is set
SHARD_OUT = 0.036                                 # what a shard's rectangle covers, root to points
GLASS = ["glass_green", "glass_brown", "glass_clear"]

TAPE_BANDS = [(0.452, 0.476), (0.560, 0.582)]


def half_width(y):
    """Half the blade's width at y."""
    for i in range(len(BL_Y) - 1):
        if y <= BL_Y[i + 1]:
            t = (y - BL_Y[i]) / (BL_Y[i + 1] - BL_Y[i])
            return BL_HW[i] + t * (BL_HW[i + 1] - BL_HW[i])
    return BL_HW[-1]


def half_thick(y):
    for i in range(len(BL_Y) - 1):
        if y <= BL_Y[i + 1]:
            t = (y - BL_Y[i]) / (BL_Y[i + 1] - BL_Y[i])
            return BL_HT[i] + t * (BL_HT[i + 1] - BL_HT[i])
    return BL_HT[-1]


def shaft_b(y):
    return (y - SHAFT_Y0) / (SHAFT_Y1 - SHAFT_Y0)


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

    # The shaft and its palm grip
    ys = [SHAFT_Y0, SHAFT_Y1]
    rings = [wc.ring((0, y, 0), X, Z, SHAFT_R, SHAFT_R, SHAFT_N) for y in ys]
    end = at.mapper(RECTS["end"])
    m.loft(rings, [shaft_b(y) for y in ys], at.mapper(RECTS["shaft"]), caps=(end, None))
    rings = [wc.ring((0, GRIP_Y, z), X, Y, GRIP_RX * f, GRIP_RY * f, 6) for z, f in GRIP_ZS]
    span = GRIP_ZS[-1][0] - GRIP_ZS[0][0]
    m.loft(rings, [(z - GRIP_ZS[0][0]) / span for z, _ in GRIP_ZS], at.mapper(RECTS["grip"]), caps=(end, end))

    # The blade: a flat middle, thinned to an edge each side; both faces share one painting
    bl = at.mapper(RECTS["blade"])

    def uv(p):
        return bl((p[2] + BL_Z) / (2.0 * BL_Z), (p[1] - BL_Y0) / (BL_Y1 - BL_Y0))

    def station(i, s):
        """Across the blade at station i on side s (+1: +X): -Z edge, flat, flat, +Z edge."""
        hw, y = BL_HW[i], BL_Y[i]
        flat = max(hw - BL_BEVEL, hw * 0.45)
        x = s * BL_HT[i]
        return [(0.0, y, -hw), (x, y, -flat), (x, y, flat), (0.0, y, hw)]

    for i in range(len(BL_Y) - 1):
        for s in (1, -1):
            a, b = station(i, s), station(i + 1, s)
            for k, lean in ((0, -0.5), (1, 0.0), (2, 0.5)):
                pts = [a[k], a[k + 1], b[k + 1], b[k]]
                m.face(pts, [uv(p) for p in pts], (s, 0.0, lean))
    for i, out in ((0, (0, -1, 0)), (len(BL_Y) - 1, (0, 1, 0))):
        front, back = station(i, 1), station(i, -1)
        pts = [front[1], front[2], back[2], back[1]]
        m.face(pts, [uv(p) for p in pts], out)
        for k in (0, 3):
            pts = [front[k], front[1 if k == 0 else 2], back[1 if k == 0 else 2]]
            m.face(pts, [uv(p) for p in pts], out)

    # The glass
    n = 0
    for side in (-1, 1):
        for y0, y1, points in SHARDS[side]:
            glass = at.mapper(RECTS[GLASS[n % len(GLASS)]])
            lean = 0.0035 * (1 if n % 2 else -1)        # each a little out of the blade's plane
            n += 1

            def at_edge(y, out, x=0.0):
                return (x + 0.0015, y, side * (half_width(y) + out))

            def glass_uv(y, out):
                return glass((y - y0) / (y1 - y0), (out + SHARD_ROOT) / (SHARD_OUT + SHARD_ROOT))

            outline = [(y0, -SHARD_ROOT, 0.0)] + [(ty, out, lean) for ty, out in points] + [(y1, -SHARD_ROOT, 0.0)]
            m.plate([at_edge(y, out, x) for y, out, x in outline], [glass_uv(y, out) for y, out, _ in outline],
                    X, thick=0.0030)

    # Tape round the blade, over the roots
    tape, edge = at.mapper(RECTS["tape"]), at.mapper(RECTS["tape_edge"])
    for y0, y1 in TAPE_BANDS:
        rings = []
        for y in (y0, y1):
            hw, ht = half_width(y) + 0.0022, half_thick(y) + 0.0016
            flat = max(hw - BL_BEVEL, hw * 0.45)
            rings.append([(0.0, y, hw), (ht, y, flat), (ht, y, -flat), (0.0, y, -hw), (-ht, y, -flat), (-ht, y, flat)])
        m.loft(rings, [0.0, 1.0], tape, caps=(edge, edge))
    return m


def main():
    mid, head = (0.0, 0.29, 0.0), (0.0, 0.50, 0.0)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.1), (0, 0, 1), 0.82, (1800, 620)),
        ("preview_head.png", head, (1, 0, 0), (0, 0, 1), 0.40, (1500, 900)),
        ("preview_head_34.png", head, (0.7, 0.5, -0.5), (0, 0, 1), 0.42, (1500, 1100)),
        ("preview_back.png", head, (-0.8, -0.3, 0.5), (0, 0, 1), 0.42, (1500, 1100)),
        ("preview_edge.png", head, (0.15, 0, -1), (0, 1, 0), 0.30, (900, 1500)),
    ]
    compare = ([("2handed", "CanoePadel", (0.0, 0.0, 0.17), 0.0),
                ("2handed", "SpearKnife", (0.0, 0.0, -0.15), 0.0)],
               ("preview_compare.png", (0.0, 0.29, 0.0), (1, 0, 0), (0, 0, 1), 0.86, (1800, 1100)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
