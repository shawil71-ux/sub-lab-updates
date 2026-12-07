#!/bin/bash
# SUB-LAB: put your own Steam artwork (library tile, wide banner, hero, logo, icon) on SUB-LAB's shortcut.
# Put the pictures (PNG or JPG) in SUB-LAB-data/Artwork with names that START with these words ("Hero 2.png" is fine):
#   tile   = the tall library tile (600 x 900)       wide = the wide banner (920 x 430)
#   hero   = the big picture on SUB-LAB's page (1920 x 620)
#   logo   = the title over the hero (transparent PNG, 16:9)     icon = the small square icon (256 x 256)
# Then double-click this file in Desktop Mode (or run it in a terminal). Return to Gaming Mode to see them.
# It only copies into Steam's own artwork folder (userdata/<you>/config/grid); a picture already there is moved to
# grid/sub-lab-old/ first, nothing is deleted. A slot with NO picture in Artwork is cleared the same way (Steam's own look);
# no logo = an invisible logo, so Steam doesn't print the name over the hero.

if [ ! -t 1 ] && [ -z "$SUBLAB_ART_TERM" ] && command -v konsole >/dev/null 2>&1; then
    SUBLAB_ART_TERM=1 exec konsole --hold -e bash "$0" "$@"           # (double-clicked: show the report in a window)
fi
cd "$(dirname "$0")" || exit 1
ROOT="$HOME/SUB-LAB-data"
[ -s card-path.txt ] && ROOT="$(head -n 1 card-path.txt)"
ART="${1:-$ROOT/Artwork}"
SUBLAB_DIR="$PWD" ART="$ART" python3 -I - <<'PY'
import os, glob, shutil, struct
art = os.environ["ART"]; here = os.environ["SUBLAB_DIR"]
def say(s): print(s, flush=True)
say("SUB-LAB - Steam artwork")
say("Pictures from: " + art)
if not os.path.isdir(art):
    say("\nThat folder isn't there. Make a folder called Artwork in SUB-LAB-data and put your pictures in it")
    say("(tile.png, wide.png, hero.png, logo.png, icon.png). Then run this again.")
    raise SystemExit(1)

def read_vdf(b):                                       # Steam's binary shortcuts.vdf -> nested dicts
    i = [0]
    def cstr():
        j = b.index(b"\0", i[0]); s = b[i[0]:j].decode("utf-8", "replace"); i[0] = j + 1; return s
    def obj():
        d = {}
        while i[0] < len(b):
            t = b[i[0]]; i[0] += 1
            if t == 8: return d
            k = cstr()
            if t == 0: d[k] = obj()
            elif t == 1: d[k] = cstr()
            elif t == 2: d[k] = struct.unpack("<i", b[i[0]:i[0] + 4])[0]; i[0] += 4
            elif t == 7: d[k] = b[i[0]:i[0] + 8]; i[0] += 8
            else: raise ValueError("unknown entry type %d" % t)
        return d
    return obj()

homes = set()
for base in ("~/.local/share/Steam", "~/.steam/steam", "~/.steam/root"):
    p = os.path.realpath(os.path.expanduser(base))
    if os.path.isdir(os.path.join(p, "userdata")): homes.add(p)
found = []
for h in homes:
    for vdf in glob.glob(os.path.join(h, "userdata", "*", "config", "shortcuts.vdf")):
        try: d = read_vdf(open(vdf, "rb").read())
        except Exception as e: say("(couldn't read %s: %s)" % (vdf, e)); continue
        for sc in d.get("shortcuts", {}).values():
            if not isinstance(sc, dict): continue
            low = {k.lower(): v for k, v in sc.items()}
            name, exe = str(low.get("appname", "")), str(low.get("exe", ""))
            if "sub-lab" in name.lower() or "sublab" in name.lower().replace(" ", "") or here in exe or "SUB-LAB/launch.sh" in exe:
                aid = low.get("appid", 0) & 0xffffffff
                if not aid:                                  # (an older shortcut: Steam works its number out from exe + name)
                    import zlib; aid = (zlib.crc32((exe + name).encode("utf-8")) & 0xffffffff) | 0x80000000
                found.append((os.path.dirname(vdf), name, aid))
if not found:
    say("\nI couldn't find SUB-LAB among your non-Steam games.")
    say("Add it in Steam first (Games > Add a Non-Steam Game), start it once, then run this again.")
    raise SystemExit(1)

SLOTS = [("tile", "p"), ("wide", ""), ("hero", "_hero"), ("logo", "_logo"), ("icon", "_icon")]
import re
pics = {}
for f in sorted(os.listdir(art), key=lambda n: (len(n), n.lower())):   # (the name only has to START with the word: "Hero logo 2.png" = hero)
    base, ext = os.path.splitext(f)
    m = re.match(r"[^a-z]*([a-z]+)", base.lower())
    if ext.lower() in (".png", ".jpg", ".jpeg") and m and m.group(1) in dict(SLOTS) and m.group(1) not in pics: pics[m.group(1)] = os.path.join(art, f)
others = [f for f in os.listdir(art) if os.path.join(art, f) not in pics.values()]
if not pics:
    say("\nNo pictures with the right names in that folder. Their names must START with tile, wide, hero, logo or icon (.png or .jpg).")
    if others: say("Found instead: " + ", ".join(sorted(others)[:8]))
    raise SystemExit(1)

done = 0
for cfg, name, appid in found:
    grid = os.path.join(cfg, "grid"); os.makedirs(grid, exist_ok=True)
    say("\nSteam shortcut \"%s\" (number %d):" % (name, appid))
    had = sorted(os.path.basename(f) for f in glob.glob(os.path.join(grid, "%d*" % appid)))
    say("  pictures Steam had for it: " + (", ".join(had) if had else "none"))
    for slot, suf in SLOTS:
        src = pics.get(slot)
        stem = "%d%s" % (appid, suf)
        olds = glob.glob(os.path.join(grid, stem + ".*"))
        for old in olds:   # (one picture per slot: an older PNG / JPG would win; no file of yours = Steam's own look again)
            keep = os.path.join(grid, "sub-lab-old"); os.makedirs(keep, exist_ok=True)
            b, e = os.path.splitext(os.path.basename(old)); dst = os.path.join(keep, b + e); n = 2
            while os.path.exists(dst): dst = os.path.join(keep, "%s (%d)%s" % (b, n, e)); n += 1
            shutil.move(old, dst)
        if not src and slot == "logo":   # (an empty logo slot makes Steam print the name over the hero: put a see-through one there)
            import zlib
            w, h = 64, 36
            def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
            png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + \
                  chunk(b"IDAT", zlib.compress(b"".join(b"\0" + b"\0" * (w * 4) for _ in range(h)))) + chunk(b"IEND", b"")
            open(os.path.join(grid, stem + ".png"), "wb").write(png); done += 1
            say("  logo   <- (invisible: no logo picture in your folder, so Steam shows no name over the hero)")
            continue
        if not src:
            if olds: say("  %-5s  cleared (no %s picture in your folder; the old one is in grid/sub-lab-old)" % (slot, slot))
            continue
        ext = ".jpg" if src.lower().endswith((".jpg", ".jpeg")) else ".png"
        shutil.copyfile(src, os.path.join(grid, stem + ext)); done += 1
        say("  %-5s  <- %s" % (slot, os.path.basename(src)))
say("\nDone: %d picture%s copied." % (done, "" if done == 1 else "s"))
say("Now double-click 'Return to Gaming Mode'. If the old picture still shows, restart the Deck once.")
missing = [s for s, _ in SLOTS if s not in pics and s != "logo"]
if missing: say("(No picture for: " + ", ".join(missing) + " - Steam shows its own there)")
PY
