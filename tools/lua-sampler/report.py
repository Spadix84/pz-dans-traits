"""Turn a lua-sampler .tsv into a readable report: who the main thread was working for.

Usage: python report.py <sample.tsv> [--top N]
"""
import glob
import os
import re
import sys
from collections import defaultdict

TOP = 25
args = [a for a in sys.argv[1:] if not a.startswith("--")]
if "--top" in sys.argv:
    TOP = int(sys.argv[sys.argv.index("--top") + 1])
    args = [a for a in args if a != str(TOP)]
path = args[0]

meta = {}
hist = []
slow_frames = []
keys = defaultdict(dict)          # scope -> {key: ms}
with open(path, encoding="utf-8", errors="replace") as fh:
    for raw in fh:
        line = raw.rstrip("\n")
        if line.startswith("#"):
            k, _, v = line[1:].partition("\t")
            meta[k] = v
        elif line.startswith("H\t"):
            _, label, count, ms = line.split("\t")
            hist.append((label, int(count), float(ms)))
        elif line.startswith("F\t"):
            slow_frames.append(line.split("\t")[1:])
        elif line.startswith("K\t"):
            _, key, ms = line.split("\t")
            scope, _, rest = key.partition("|")
            keys[scope][rest] = float(ms)

# ---------------------------------------------------------------- mods

_names = {}


def _mod_name(mod_dir, fallback):
    if mod_dir in _names:
        return _names[mod_dir]
    name = fallback
    cands = sorted(glob.glob(os.path.join(mod_dir, "42*", "mod.info")), reverse=True)
    cands += [os.path.join(mod_dir, "mod.info"), os.path.join(mod_dir, "common", "mod.info")]
    for c in cands:
        try:
            with open(c, encoding="utf-8", errors="replace") as fh:
                for ln in fh:
                    if ln.lower().startswith("name="):
                        name = ln.split("=", 1)[1].strip()
                        break
            break
        except OSError:
            continue
    _names[mod_dir] = name
    return name


PATTERNS = [
    re.compile(r"^(.*/workshop/content/108600/\d+/mods/([^/]+))/", re.I),
    re.compile(r"^(.*/zomboid/workshop/[^/]+/contents/mods/([^/]+))/", re.I),
    re.compile(r"^(.*/zomboid/mods/([^/]+))/", re.I),
]


def mod_of(file_):
    if not file_ or file_ == "null":
        return "(unknown)"
    p = file_.replace("\\", "/")
    for pat in PATTERNS:
        m = pat.match(p)
        if m:
            return _mod_name(m.group(1), m.group(2))
    low = p.lower()
    if "/projectzomboid/media/" in low or low.startswith("media/"):
        return "Vanilla"
    return "(other) " + os.path.dirname(p)[-40:]


def rel(file_):
    p = (file_ or "?").replace("\\", "/")
    i = p.lower().rfind("/media/lua/")
    return p[i + len("/media/lua/"):] if i >= 0 else os.path.basename(p)


def func(fid):
    parts = fid.split("|")
    if len(parts) < 3:
        return fid, "(unknown)"
    file_, name, line = parts[0], parts[1], parts[2]
    return "%s:%s %s" % (rel(file_), line, name), mod_of(file_)


# ---------------------------------------------------------------- totals

def scope_total(scope):
    return sum(v for k, v in keys[scope].items() if k.startswith("S|")) or 1e-9


ALL, SLOW, BAD = scope_total("A"), scope_total("SLOW"), scope_total("BAD")
frames = int(meta.get("frames", "0")) or 1
secs = float(meta.get("seconds", "0")) or 1e-9
samples = int(meta.get("samples", "0"))


def pick(scope, prefix):
    return {k[len(prefix):]: v for k, v in keys[scope].items() if k.startswith(prefix)}


def table(title, rows, note=None, top=None):
    """rows: {label: (all_ms, slow_ms, bad_ms)}"""
    print()
    print("== %s ==" % title)
    if note:
        print("   " + note)
    print("   %8s %7s %7s %7s  %s" % ("ms/frame", "all", "slow", "bad", ""))
    for label, (a, s, b) in sorted(rows.items(), key=lambda kv: -kv[1][0])[:top or TOP]:
        print("   %8.3f %6.1f%% %6.1f%% %6.1f%%  %s" % (a / frames, 100 * a / ALL, 100 * s / SLOW, 100 * b / BAD, label))


def merged(prefix, label_fn):
    rows = defaultdict(lambda: [0.0, 0.0, 0.0])
    for i, scope in enumerate(("A", "SLOW", "BAD")):
        for k, v in pick(scope, prefix).items():
            rows[label_fn(k)][i] += v
    return {k: tuple(v) for k, v in rows.items() if k is not None}


# ---------------------------------------------------------------- report

print("Lua sampler: %s" % os.path.basename(path))
print("%.0f s sampled, %d samples (%.0f a second, largest gap %s ms), %d frames = %.1f fps, %s of them with the game ticking" % (
    secs, samples, samples / secs, meta.get("maxSampleGapMs", "?"), frames, frames / secs, meta.get("tickingFrames", "?")))
if "exactFrames" in meta:
    print("frame lengths taken from the game's own render clock for %s of the frames (to the millisecond)" % meta["exactFrames"])
else:
    print("frame lengths are sums of samples, so they are only good to about 3 ms")
if "error" in meta:
    print("SAMPLER ERROR: " + meta["error"])
print()
print("Frame times (a frame at 60 a second is 16.7 ms):")
tot_ms = sum(h[2] for h in hist) or 1e-9
for label, count, ms in hist:
    print("   %9s ms: %6d frames  %5.1f%% of frames  %5.1f%% of the time" % (label, count, 100.0 * count / frames, 100 * ms / tot_ms))
print("   slow = %s ms or more, bad = %s ms or more; the columns below give the share of the main thread's time" % (
    meta.get("slowMs"), meta.get("badMs")))
print("   in all frames, in slow frames only and in bad frames only.")

table("Main thread: what it was doing", merged("S|", lambda k: k), top=12)

nt = {k[2:]: v for k, v in keys["NT"].items()}
if nt:
    print("   (frames where the game was not ticking, paused or in a menu: %.1f s)" % (sum(nt.values()) / 1000.0))
if keys["STALL"]:
    print("   (frames of 2 s or more, left out of everything: %.1f s)" % (scope_total("STALL") / 1000.0))

table("Lua by mod, own code (that mod's function was the one running, or the one calling into the game)",
      merged("LS|", lambda k: func(k)[1]))
table("Lua by mod, anywhere on the stack (includes what it calls and what calls through it)",
      merged("LF|", mod_of))


def root_label(k):
    cat, _, rest = k.partition("|")
    fid, _, type_ = rest.rpartition("|")
    name, mod = func(fid)
    return cat, "%-28s %s  [%s]" % (type_ or "-", name, mod)


table("UI: what was being drawn or updated (the element the game called into, everything under it counted)",
      merged("LR|", lambda k: root_label(k)[1] if root_label(k)[0] == "ui" else None), top=40)
table("Event handlers and other Lua entered from the engine (everything under it counted)",
      merged("LR|", lambda k: root_label(k)[1] if root_label(k)[0] != "ui" else None), top=30)
table("What entered Lua", merged("LE|", lambda k: k.replace("|", ": ", 1)), top=15)

# hottest functions with the Java calls they were in
calls = defaultdict(lambda: defaultdict(float))
for k, v in pick("A", "LJ|").items():
    fid, _, leaf = k.rpartition("|")
    calls[fid][leaf] += v
print()
print("== Hottest Lua functions (own time), with the game calls they spent it in ==")
print("   %8s %7s %7s  %s" % ("ms/frame", "all", "slow", ""))
slow_ls = pick("SLOW", "LS|")
for fid, a in sorted(pick("A", "LS|").items(), key=lambda kv: -kv[1])[:TOP + 15]:
    name, mod = func(fid)
    print("   %8.3f %6.1f%% %6.1f%%  %s  [%s]" % (a / frames, 100 * a / ALL, 100 * slow_ls.get(fid, 0) / SLOW, name, mod))
    inner = sorted(calls[fid].items(), key=lambda kv: -kv[1])[:3]
    if inner:
        print("   %24s in: %s" % ("", ", ".join("%s %.0f%%" % (n, 100 * v / a) for n, v in inner)))

table("Java that belongs to a mod, anywhere on the stack (name = its top package)", merged("J|", lambda k: k), top=12)
table("Engine, no Lua on the stack: innermost game method (owner: prefix = a mod's Java)", merged("E|", lambda k: k), top=30)
table("Main thread idle: where it was waiting out the frame", merged("I|", lambda k: k), top=6)
table("Engine, no Lua on the stack: outer call chain", merged("P|", lambda k: k), top=20)
table("Main thread waiting on something", merged("W|", lambda k: k), top=10)
table("Render thread (sampled every other time)", merged("R|", lambda k: k), top=20)

print()
print("== Slow frames: %d of %d (%.1f%%), worst 30 ==" % (len(slow_frames), frames, 100.0 * len(slow_frames) / frames))
for f in sorted(slow_frames, key=lambda f: -float(f[1]))[:30]:
    at, dur, ticking, states = f[0], f[1], f[2], f[3]
    print("   %7.1f ms at %6ss%s  %s" % (float(dur), at, "" if ticking == "1" else " (not ticking)", states))
    for d in f[4:7]:
        ms, _, key = d.partition(" ")
        kind, _, rest = key.partition("|")
        if kind == "LR":
            label = "under " + root_label(rest)[1]
        elif kind == "LS":
            label = "in " + "%s [%s]" % func(rest)
        else:
            label = {"E": "engine ", "W": "waiting "}.get(kind, kind + " ") + rest
        print("   %10s ms %s" % (ms, " ".join(label.split())))
