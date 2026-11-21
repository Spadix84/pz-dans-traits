# Weapon models

Weapons modelled from scripts, in the game's own model space and written straight to the
game's model format (DirectX `.X` text, what vanilla's weapons are), so nothing is lost
or turned round in an exporter.

| File | |
|---|---|
| `weapon_common.py` | shared: a face list with texture coordinates, the `.X` writer and reader, Blender previews |
| `install.py` | copies each weapon's model, texture and icon into the Dan's Weapons mod (`DansWeapons/`) |
| `hockeycleaver/` | the hockey stick cleaver |
| `glaive/` | the bread knife glaive |
| `cutlerymace/` | the cutlery mace |
| `sock/` | the lock in a sock and the sock flail (two models, one texture) |
| `millwallbrick/` | the Millwall brick: folded newspapers bound with string (128x128 texture) |
| `doorknobcudgel/` | the doorknob cudgel: the cutlery mace's club with a brass knob each side (128x128) |
| `hosecosh/` | the hose cosh: a lumpy, drooping rubber hose with taped ends (128x128) |
| `trophymaul/` | the trophy maul: a gold trophy bound across the end of a long handle, base first |
| `lacrosse/` | the loaded lacrosse stick: a padlock taped into the pocket of a lacrosse stick |
| `glasspaddle/` | the glass-edged paddle: a canoe paddle turned edge on, bottle glass along both edges |
| `dartcue/` | the dart cue: three darts taped round the tip of a pool cue |
| `bundledirons/` | the bundled irons: three golf clubs taped together, heads splayed |
| `texture_common.py` | shared: the texture canvas (painted four times too big and shrunk), the colours, wood, duct tape and steel |
| `icon_common.py` | shared: the 32x32 inventory icon, drawn on the diagonal with a dark rim |

## The model space

Measured from vanilla's ice hockey stick, fire axe and meat cleaver:

- **+Y** runs along the weapon away from the hand. The grip is at the origin; the butt
  sits a little behind it (the ice hockey stick is y -0.093 to 0.674).
- **-Z** is the cutting edge (the fire axe and the meat cleaver both cut that way).
- **X** is the thin way.
- A unit is about half a metre for long weapons (the 1.5 m stick is 0.77), and small
  things are drawn big (the cleaver is 0.24).
- Faces are wound counter-clockwise seen from outside. Texture coordinates measure v
  from the top of the image.

## Hockey stick cleaver

An ice hockey stick with a meat cleaver lashed to the far end: the cleaver's handle
taped flat along the shaft with two bands of duct tape, wire through the hole in the
blade's corner, the cleaver's edge one way and the stick's own blade the other. 168
triangles, one 256x256 texture.

| File | |
|---|---|
| `build_hockeycleaver.py` | the measurements, the texture layout and the mesh; run in Blender it writes the model, the `.blend` and the previews |
| `make_texture.py` | paints `HockeyStickCleaver.png` from the same measurements (numpy, Pillow) |
| `HockeyStickCleaver.X` | the game's model |
| `HockeyStickCleaver.png` | its texture |
| `make_icon.py` | draws `Item_HockeyStickCleaver.png`, the 32x32 inventory icon (drawn, not rendered: at that size the model is a line), and `icon_preview.png` |
| `hockeycleaver.blend` | the model, to look around |
| `preview_*.png` (not committed) | side, back, edge-on, the head close up and at 3/4; `preview_compare.png` puts it beside vanilla's stick, axe and cleaver at the same scale |

```
cd hockeycleaver
python make_texture.py
python make_icon.py
blender --background --factory-startup --python build_hockeycleaver.py -- --game "<the game's folder>/media"
```

`--game` is only for the comparison picture. Then `python ../install.py` copies the model,
the texture and the icon into the mod.

**In the mod:** Dan's Weapons (`DansWeapons/`) has it as `Base.HockeyStickCleaver`. The
model sits in `media/models_X/weapons/2handed/`, the texture in
`media/textures/weapons/2handed/`, and the model script
(`DansWeapons/42/media/scripts/DansWeapons_models.txt`) names the mesh. Its two
attachments are the fire axe's hand position (the same edge direction) and the fire axe's
turn on the ground with the ice hockey stick's offset. They have not been tried in game;
the game's attachment editor (debug mode) is the place to settle them.

## The others

Each folder has the same three scripts (`build_<name>.py` for Blender, `make_texture.py`,
`make_icon.py`) and the same outputs. They use what `weapon_common.py` gained after the
hockey stick cleaver: `ring` and `Mesh.loft` for round, tapering or bent shafts, `Mesh.plate`
for thin sheets seen from both sides, and `run`, a build script's whole main.

- **Bread knife glaive** (`glaive/`, 110 triangles): a six-sided broom handle, the knife's
  handle taped flat against its -Z face, the blade running on past the pole's end, edge
  towards -Z. The serrations are painted.
- **Cutlery mace** (`cutlerymace/`, 216 triangles): a turned club with three forks and three
  butter knives on its head's six flats, their stems under two bands of tape and their
  ends bent out 22 degrees. The same all the way round.
- **Lock in a sock** and **sock flail** (`sock/`, 188 and 254 triangles): a sock skinned
  over a row of rings that sag towards -Z, a knot, and a flat toe with the padlock painted
  showing through. A weapon is one rigid shape in the game, so it is modelled mid-swing,
  not hanging. The flail adds a small six-sided handle and a band of tape.
- **Millwall brick** (`millwallbrick/`, 244 triangles, 128x128): an eight-sided strip of
  folded newspaper, deeper than it is wide, squeezed where two bindings of string bite,
  rounded over at the fold (the end that hits) and showing its page edges at the other.
- **Doorknob cudgel** (`doorknobcudgel/`, 380 triangles, 128x128): the cutlery mace's club
  a little shorter, with a brass knob each side of its head (a rose plate, a neck, the
  knob), towards -Z and +Z so one leads the swing.
- **Hose cosh** (`hosecosh/`, 244 triangles, 128x128): a rubber hose, lumpy where the
  filling sits and drooping towards -Z past the hand, each end folded flat under a band of
  duct tape.
- **Trophy maul** (`trophymaul/`, 316 triangles): a long handle with a trophy standing
  across its end, the stem against the handle's +X side under a lump of crosswise tape:
  the wooden base (a brass plaque on its side, worn felt underneath) towards -Z as the
  striking face, the gold cup and its two handles towards +Z.

These four use two more `Mesh` helpers: `band` (one strip between two rings with the way
it faces given, for a flat rim or the inside of a cup, where `loft` cannot tell) and `fan`
(a flat lid over a ring).

The sports sticks (2026-11-21), each in vanilla's own sizes and colours for the stick it is
made from, and all on 256x256 textures:
- **Loaded lacrosse stick** (`lacrosse/`, 396 triangles): a wooden shaft and a dark grey
  head lying across the swing (wide in X), its hoop a four-sided rail lofted along a
  teardrop line. The pocket is a bowl of two bands and a flat bottom hanging towards -Z,
  drawn twice (outside and inside) and painted as a diamond mesh over shadow. A brass
  padlock lies in it, shackle towards the scoop, under two strips of tape crossed over the
  open face and turned down the outside of each sidewall.
- **Glass-edged paddle** (`glasspaddle/`, 208 triangles): vanilla's canoe paddle lies flat
  across the swing; this one is turned edge on (the blade in the Y-Z plane), so its -Z
  edge leads as a blade's does. A flat middle thinned to each edge, both faces sharing one
  painting; five shards a side as thin plates set into the edge, each leaning a little out
  of the blade's plane, in green, brown and clear glass; two turns of tape over their
  roots, and the glue painted along both edges.
- **Dart cue** (`dartcue/`, 268 triangles): a six-sided tapering cue (dark butt, linen
  wrap, stained points, a white ferrule) with three darts a third of a turn apart, each
  put in place by `placer` along its own leaning line: barrels against the cue's last
  inch, points closing together past its tip, flights (two crossed vanes: red, blue,
  yellow) standing off behind. One turn of tape, drawn out over each barrel and in
  between.
- **Bundled irons** (`bundledirons/`, 246 triangles): three clubs with their grips in a
  triangle, each a rubber grip, a thin steel shaft, a hosel and a wedge of a head (thick
  at the sole, thin at the top line, the sole not square to the shaft). The longest
  points straight towards -Z; the other two are a little shorter each and turned 38
  degrees to either side, so the heads stand like a claw. Three turns of tape.
