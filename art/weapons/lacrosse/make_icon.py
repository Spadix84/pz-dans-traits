"""Draw the loaded lacrosse stick's 32x32 inventory icon (see ../icon_common.py).

    python make_icon.py       writes Item_LoadedLacrosseStick.png and icon_preview_LoadedLacrosseStick.png
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import icon_common as ic  # noqa: E402

PLASTIC, NET, NET_DARK = (58, 58, 64), (190, 190, 186), (120, 120, 120)
BRASS, BRASS_DARK = (214, 176, 82), (146, 112, 44)

i = ic.Icon(butt=(2.5, 29.5), tip=(15.5, 16.5))
L = i.length
# the shaft
i.quad(0.0, L, -1.0, 1.0, ic.WOOD)
i.quad(0.0, L, 0.4, 1.0, ic.WOOD_DARK)
i.quad(1.5, 7.5, -1.0, 1.0, ic.WOOD_DARK)
# the head: a teardrop hoop, the net inside it
hoop = [(L - 1.0, 1.3), (L + 5.0, 4.4), (L + 10.5, 5.6), (L + 14.2, 4.0), (L + 15.6, 0.0)]
outer = hoop + [(u, -v) for u, v in hoop[-2::-1]]
i.poly(outer, PLASTIC)
c = L + 9.0
inner = [(c + (u - c) * 0.80, v * 0.74) for u, v in outer]
i.poly(inner, NET)
for k in range(-1, 3):                               # the mesh
    for lean in (1.0, -1.0):
        u = c + 2.4 * k - 0.6
        i.poly([(u - lean * 2.3, -2.5), (u - lean * 2.3 + 0.55, -2.5), (u + lean * 2.3 + 0.55, 2.5), (u + lean * 2.3, 2.5)], NET_DARK)
# the padlock in the pocket: shackle towards the scoop
i.quad(c + 1.4, c + 4.8, -1.9, 1.9, ic.STEEL_LIGHT)
i.quad(c + 1.4, c + 3.7, -0.8, 0.8, NET)
i.quad(c - 3.2, c + 1.8, -2.8, 2.8, BRASS)
i.quad(c - 3.2, c + 1.8, 1.4, 2.8, BRASS_DARK)
# a turn of tape over it, sidewall to sidewall
i.poly([(c - 2.2, -5.2), (c - 0.8, -5.4), (c + 0.6, 5.4), (c - 0.8, 5.2)], ic.DUCT)
i.save(HERE, "Item_LoadedLacrosseStick.png")
