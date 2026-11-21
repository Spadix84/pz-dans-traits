"""Build the trophy maul: a trophy bound across the end of a long handle, its heavy
wooden base the striking face.

  python make_texture.py
  blender --background --factory-startup --python build_trophymaul.py -- [--game <the game's media folder>]

Writes TrophyMaul.X, trophymaul.blend and preview_*.png next to this file.

In the game's weapon space (see ../weapon_common.py): +Y along the handle away from the
hand, the grip at the origin, the striking face towards -Z (where a blade's edge would
be). Sizes from vanilla's long handle (y -0.03 to 0.48, 0.025 across) and sledgehammer
(a head 0.12 across).

The trophy stands across the handle, its stem lying against the handle's +X side:
  pole    a long handle, six-sided
  base    a square block of dark wood with a brass plaque: the face that hits
  plinth  a gold collar on the base
  stem    slim, with a knuckle; this is what the binding goes round
  cup     flaring to a rim, a dark hollow inside, a handle each side (along the pole)
  tape    a lump of duct tape, wound crosswise round stem and pole

No Blender imports at the top, so make_texture.py can read the layout.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import weapon_common as wc  # noqa: E402

NAME = "TrophyMaul"
TEXTURE = NAME + ".png"
SIZE = 256

RECTS = {
    "pole":      (0, 0, 40, 256),       # once round the pole across, butt at the top
    "gold":      (44, 0, 172, 120),     # stem and cup: once round across, the plinth at the top, the rim at the bottom
    "inside":    (176, 0, 224, 48),     # looking into the cup: the rim round the outside
    "ear":       (228, 0, 252, 48),     # a handle (and the plinth): plain gold
    "base":      (44, 124, 108, 160),   # a side of the base, the cup's side at the top
    "plaque":    (112, 124, 176, 160),  # the side with the plaque
    "face":      (180, 124, 244, 188),  # the base's underside: what hits
    "base_top":  (44, 164, 108, 228),
    "tape":      (112, 164, 240, 228),  # the binding: once round across
    "tape_edge": (180, 232, 212, 244),
    "end":       (216, 232, 236, 252),  # end grain
}

POLE_Y0, POLE_Y1 = -0.030, 0.490
POLE_R, POLE_N = 0.0125, 6
GRIP_Y0, GRIP_Y1 = -0.020, 0.150                  # darkened by hands (painted)

N = 8                                             # sides of the trophy's round parts
TX, TY = 0.0235, 0.445                            # the trophy's axis: beside the pole, near its end
BASE_H, BASE_Z0, BASE_Z1 = 0.031, -0.068, -0.034  # half its width; the face; its top
PLINTH_H, PLINTH_Z1 = 0.022, -0.026
# (z, radius) up the stem and the cup
PROFILE = [(-0.026, 0.0150), (-0.018, 0.0090), (0.004, 0.0090), (0.009, 0.0140), (0.015, 0.0085),
           (0.020, 0.0120), (0.031, 0.0270), (0.052, 0.0350), (0.090, 0.0390), (0.116, 0.0440)]
RIM_Z, RIM_R = PROFILE[-1]
RIM_IN, HOLLOW_Z, HOLLOW_R = 0.0395, 0.104, 0.0360
# a handle's outline in (out from the axis, z): the outer edge, then the inner
EAR_OUT = [(0.0350, 0.050), (0.0600, 0.056), (0.0680, 0.080), (0.0590, 0.103), (0.0400, 0.108)]
EAR_IN = [(0.0350, 0.061), (0.0520, 0.065), (0.0570, 0.080), (0.0510, 0.094), (0.0400, 0.097)]
EAR_BOX = (0.033, 0.070, 0.048, 0.110)            # what the ear's rectangle covers: out0, out1, z0, z1

TAPE_X, TAPE_Z = 0.0105, -0.0045                  # the lump's middle
TAPE_RX, TAPE_RZ = 0.0275, 0.0185
TAPE_YS = [(-0.031, 0.70), (-0.021, 1.0), (0.021, 1.0), (0.031, 0.70)]   # (from the trophy's axis, how full)


def pole_b(y):
    return (y - POLE_Y0) / (POLE_Y1 - POLE_Y0)


def gold_b(z):
    return (z - PROFILE[0][0]) / (RIM_Z - PROFILE[0][0])


def build():
    at = wc.Atlas(SIZE)
    m = wc.Mesh()
    X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

    # The pole
    ys = [POLE_Y0, POLE_Y1]
    rings = [wc.ring((0, y, 0), X, Z, POLE_R, POLE_R, POLE_N) for y in ys]
    end = at.mapper(RECTS["end"])
    m.loft(rings, [pole_b(y) for y in ys], at.mapper(RECTS["pole"]), caps=(end, end))

    # The base and its gold collar
    side = at.mapper(RECTS["base"], along="u")
    m.box(TX - BASE_H, TX + BASE_H, TY - BASE_H, TY + BASE_H, BASE_Z0, BASE_Z1,
          {"-z": at.mapper(RECTS["face"]), "+z": at.mapper(RECTS["base_top"]),
           "+x": at.mapper(RECTS["plaque"], along="u"), "-x": side, "ends": at.mapper(RECTS["base"])})
    plain = at.mapper(RECTS["ear"])
    m.box(TX - PLINTH_H, TX + PLINTH_H, TY - PLINTH_H, TY + PLINTH_H, BASE_Z1, PLINTH_Z1, {"all": plain}, skip=("-z",))

    # Stem and cup
    rings = [wc.ring((TX, TY, z), X, Y, r, r, N) for z, r in PROFILE]
    m.loft(rings, [gold_b(z) for z, _ in PROFILE], at.mapper(RECTS["gold"]))
    inside = at.mapper(RECTS["inside"])

    def looking_in(p):
        return inside(0.5 + 0.5 * (p[0] - TX) / RIM_R, 0.5 + 0.5 * (p[1] - TY) / RIM_R)

    lip = wc.ring((TX, TY, RIM_Z), X, Y, RIM_IN, RIM_IN, N)
    floor = wc.ring((TX, TY, HOLLOW_Z), X, Y, HOLLOW_R, HOLLOW_R, N)
    m.band(rings[-1], lip, looking_in, Z)
    m.band(lip, floor, looking_in, lambda c: (TX - c[0], TY - c[1], 0.0))
    m.fan(floor, looking_in, Z)

    # The cup's two handles, flat, in line with the pole
    ear = at.mapper(RECTS["ear"])
    o0, o1, z0, z1 = EAR_BOX
    for s in (1.0, -1.0):
        def at_ear(out, z):
            return (TX, TY + s * out, z)

        def ear_uv(out, z):
            return ear((out - o0) / (o1 - o0), (z - z0) / (z1 - z0))

        for i in range(len(EAR_OUT) - 1):
            quad = [EAR_OUT[i], EAR_OUT[i + 1], EAR_IN[i + 1], EAR_IN[i]]
            m.plate([at_ear(*q) for q in quad], [ear_uv(*q) for q in quad], X, thick=0.004)

    # The binding
    tape, edge = at.mapper(RECTS["tape"]), at.mapper(RECTS["tape_edge"])
    rings = [wc.ring((TAPE_X, TY + dy, TAPE_Z), X, Z, TAPE_RX * f, TAPE_RZ * f, N, turn=0.0625) for dy, f in TAPE_YS]
    span = TAPE_YS[-1][0] - TAPE_YS[0][0]
    m.loft(rings, [(dy - TAPE_YS[0][0]) / span for dy, _ in TAPE_YS], tape, caps=(edge, edge))
    return m


def main():
    mid, head = (0.0, 0.23, 0.02), (0.01, 0.445, 0.025)
    shots = [
        ("preview_side.png", mid, (1, 0, 0.2), (0, 0, 1), 0.62, (1800, 760)),
        ("preview_head.png", head, (1, 0.15, 0.2), (0, 0, 1), 0.30, (1500, 1100)),
        ("preview_head_34.png", head, (0.7, 0.6, 0.5), (0, 0, 1), 0.32, (1500, 1200)),
        ("preview_back.png", head, (-1, 0.2, 0.3), (0, 0, 1), 0.30, (1500, 1100)),
        ("preview_face.png", head, (0.3, 0.3, -1), (0, 1, 0), 0.30, (1300, 1100)),
    ]
    compare = ([("2handed", "Sledgehammer", (0.0, 0.0, 0.22), 0.0),
                ("2handed", "TableLeg", (0.0, 0.0, -0.16), 0.0)],
               ("preview_compare.png", (0.0, 0.31, 0.04), (1, 0, 0), (0, 0, 1), 0.80, (1800, 1300)))
    wc.run(NAME, TEXTURE, build(), HERE, shots, compare)


if __name__ == "__main__":
    main()
