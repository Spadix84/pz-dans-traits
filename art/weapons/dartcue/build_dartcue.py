"""Build the dart cue: three darts bound round the tip of a pool cue, points forward.

  python make_texture.py
  blender --background --factory-startup --python build_dartcue.py -- [--game <the game's media folder>]

Writes DartCue.X, dartcue.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y along the cue away from the
hand, the grip at the origin. It is the same all the way round. Sizes and colours from
vanilla's pool cue (y -0.064 to 0.642, 0.022 across at the butt; pale maple, dark brown
points, a dark butt, a white ferrule and a blue tip) and its crafted spear (to y 0.68).

  cue     six-sided, tapering to the tip
  darts   three, a third of a turn apart: barrels against the cue's last inch, points
          closing together past its tip, flights standing off behind (red, blue, yellow)
  bind    one turn of duct tape round the barrels and the cue

No Blender imports at the top, so make_texture.py can read the layout.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "DartCue"
TEXTURE = NAME + ".png"
SIZE = 256

RECTS = {
    "cue":           (0, 0, 36, 256),       # once round across, butt at the top
    "barrel":        (40, 0, 72, 64),       # once round across, the stem's end at the top
    "stem":          (76, 0, 88, 48),
    "point":         (92, 0, 104, 48),
    "flight_red":    (108, 0, 156, 56),     # one vane pair: its back edge at the top
    "flight_blue":   (160, 0, 208, 56),
    "flight_yellow": (108, 60, 156, 116),
    "bind":          (40, 120, 168, 152),   # once round across
    "bind_edge":     (172, 60, 204, 72),
    "end":           (172, 76, 192, 96),    # the butt's rubber bumper
    "tip":           (196, 76, 216, 96),    # chalked leather
}

# the cue: (y, radius)
CUE = [(-0.064, 0.0115), (0.110, 0.0108), (0.300, 0.0088), (0.560, 0.0060), (0.600, 0.0054)]
CUE_N = 6
CUE_Y0, CUE_Y1 = CUE[0][0], CUE[-1][0]
WRAP_Y0, WRAP_Y1 = 0.020, 0.140                   # the linen wrap (painted)
POINTS_Y1 = 0.300                                 # where the dark points run out
FERRULE_Y0 = 0.572

# a dart, along its own length from the tail: flights, stem, barrel, point
TAIL_Y, TAIL_OUT = 0.508, 0.0190                  # where its tail is: along the cue, out from its middle
TIP_Y, TIP_OUT = 0.655, 0.0045
FLIGHT = [(0.000, 0.0110), (0.010, 0.0140), (0.040, 0.0015)]          # (along, half width)
FLIGHT_L, FLIGHT_W = 0.040, 0.0150                # what a flight's rectangle covers
STEM = (0.036, 0.066, 0.0022)
BARREL = [(0.066, 0.0030), (0.074, 0.0046), (0.100, 0.0046), (0.112, 0.0028)]
POINT_R = 0.0016
TURNS = (0.25, 0.25 + 1.0 / 3.0, 0.25 + 2.0 / 3.0)   # where round the cue each dart sits
COLOURS = ("flight_red", "flight_blue", "flight_yellow")

BIND_Y0, BIND_Y1 = 0.576, 0.601
BIND_OUT, BIND_IN = 0.0166, 0.0104                # over a barrel; between two


def cue_b(y):
    return (y - CUE_Y0) / (CUE_Y1 - CUE_Y0)


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    X, Z = (1, 0, 0), (0, 0, 1)

    # The cue
    rings = [wc.ring((0, y, 0), X, Z, r, r, CUE_N) for y, r in CUE]
    m.loft(rings, [cue_b(y) for y, _ in CUE], at.mapper(RECTS["cue"]),
           caps=(at.mapper(RECTS["end"]), at.mapper(RECTS["tip"])))

    # The darts
    barrel, stem, point = at.mapper(RECTS["barrel"]), at.mapper(RECTS["stem"]), at.mapper(RECTS["point"])
    for turn, colour in zip(TURNS, COLOURS):
        t = 2.0 * math.pi * turn
        out = (math.cos(t), 0.0, math.sin(t))
        round_ = (-math.sin(t), 0.0, math.cos(t))
        tail = wc.add(wc.scale(out, TAIL_OUT), (0.0, TAIL_Y, 0.0))
        tip = wc.add(wc.scale(out, TIP_OUT), (0.0, TIP_Y, 0.0))
        length = math.sqrt(wc.dot(wc.sub(tip, tail), wc.sub(tip, tail)))
        along = wc.unit(wc.sub(tip, tail))
        across = wc.unit(wc.sub(out, wc.scale(along, wc.dot(out, along))))
        place = wc.placer(tail, across, along, round_)

        def disc(b, r, n, turn=0.0):
            return wc.ring(place(0.0, b, 0.0), across, round_, r, r, n, turn)

        # flights: two vanes crossed, each seen from both sides
        flight = at.mapper(RECTS[colour])
        for vane in (0, 1):
            def at_vane(b, w):
                return place(w, b, 0.0) if vane == 0 else place(0.0, b, w)

            def vane_uv(b, w):
                return flight(0.5 + 0.5 * w / FLIGHT_W, b / FLIGHT_L)

            for i in range(len(FLIGHT) - 1):
                (b0, w0), (b1, w1) = FLIGHT[i], FLIGHT[i + 1]
                quad = [(b0, -w0), (b0, w0), (b1, w1), (b1, -w1)]
                m.plate([at_vane(*q) for q in quad], [vane_uv(*q) for q in quad],
                        round_ if vane == 0 else across, thick=0.0012)
        # stem, barrel, point
        m.loft([disc(STEM[0], STEM[2], 3), disc(STEM[1], STEM[2], 3)], [0.0, 1.0], stem)
        span = BARREL[-1][0] - BARREL[0][0]
        plain = at.mapper(RECTS["barrel"], a_range=(0.3, 0.6), b_range=(0.02, 0.10))
        m.loft([disc(b, r, 5) for b, r in BARREL], [(b - BARREL[0][0]) / span for b, _ in BARREL], barrel,
               caps=(plain, plain))
        m.loft([disc(BARREL[-1][0], POINT_R, 3), disc(length, 0.0002, 3)], [0.0, 1.0], point)

    # The binding: out over each barrel, in between them
    rings = []
    for y in (BIND_Y0, BIND_Y1):
        ring = []
        for k in range(6):
            t = 2.0 * math.pi * (0.25 + k / 6.0)
            r = BIND_OUT if k % 2 == 0 else BIND_IN
            ring.append((r * math.cos(t), y, r * math.sin(t)))
        rings.append(ring)
    edge = at.mapper(RECTS["bind_edge"])
    m.loft(rings, [0.0, 1.0], at.mapper(RECTS["bind"]), caps=(edge, edge))
    return m


def main():
    mid, head = (0.0, 0.295, 0.0), (0.0, 0.575, 0.0)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.25), (0, 0, 1), 0.80, (1800, 420)),
        ("preview_head.png", head, (1, 0, 0.2), (0, 0, 1), 0.24, (1500, 800)),
        ("preview_head_34.png", head, (0.7, 0.6, 0.5), (0, 0, 1), 0.24, (1500, 1100)),
        ("preview_back.png", head, (-0.6, -0.7, 0.4), (0, 0, 1), 0.24, (1500, 1100)),
    ]
    compare = ([("2handed", "PoolCue", (0.0, 0.0, 0.10), 0.0),
                ("2handed", "SpearCrafted", (0.0, 0.0, -0.10), 0.0)],
               ("preview_compare.png", (0.0, 0.295, 0.0), (1, 0, 0), (0, 0, 1), 0.82, (1800, 800)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
