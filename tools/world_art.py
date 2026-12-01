"""M05 procedural world art lots (original pixel art, native resolution, real alpha).
Lots: A vegetation (tufts, flowers, ferns, bushes, reeds, rocks), B crops + beds,
C objects/tools (bucket, can, crate, barrel/cistern, scarecrow, wheelbarrow, tool rack,
lantern), shared 1px dark outline and soft contact shadows. Manifest: godot/data/world_art.json
Run: python tools/world_art.py   (needs only Pillow; uses the Cv painter of animal_rig.py)
"""
import json, math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from animal_rig import Cv, hexc, shade  # noqa: E402
from PIL import Image  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "godot/data/world_art"
OL = hexc('#2b2a1c')
MAN = {"schema": 1, "note": "Procedural candidate art; human approval pending.", "sprites": {}}

SEASON_GRASS = [(hexc('#7aa044'), hexc('#4f7a34')), (hexc('#6c9238'), hexc('#456f2e')),
                (hexc('#b0a050'), hexc('#7d7a38')), (hexc('#a9ad94'), hexc('#7a8068'))]


def hashf(*a):
    n = 2166136261
    for v in a:
        n = ((n ^ int(v * 1000)) * 16777619) & 0xFFFFFFFF
    return (n >> 8) / float(1 << 24)


def mk(w, h, k=1.0, outline=OL):
    return Cv(w, h, k, outline)


def blade(cv, x, h, lean, col, wd=1.3, curve=0.0):
    mid = (x + lean * 0.5 + curve, -h * 0.55)
    cv.paint([cv.cap((x, 0), mid, wd), cv.cap(mid, (x + lean, -h), wd * 0.8)], col)


def shadow(cv, cx, cy, rx, ry, a=70):
    m = cv.mask(cv.ell(cx, cy, rx, ry))
    layer = Image.new('RGBA', (cv.w, cv.h), (20, 28, 12, a))
    cv.img.paste(layer, mask=m)


def save(cv, name, outline=True, anchor=None, meta=None):
    OUT.mkdir(parents=True, exist_ok=True)
    img = cv.finish() if outline else cv.img
    img.save(OUT / f"{name}.png")
    MAN["sprites"][name] = {"file": f"world_art/{name}.png", "size": [cv.w, cv.h], "anchor": list(anchor or (cv.w / 2.0, cv.h - 3.0))}
    if meta:
        MAN["sprites"][name].update(meta)


# ---------------------------------------------------------------- lot A: vegetation
def tuft(season, v):
    cv = mk(20, 14)
    base, dark = SEASON_GRASS[season]
    n = 7 + v
    # back row darker, front row lighter: layered blades give depth without an outline
    for layer, col in ((0, shade(dark, 0.85)), (1, dark), (2, base)):
        for i in range(n - layer * 2):
            x = -7 + i * (14.0 / max(n - layer * 2 - 1, 1)) + (hashf(season, v, i, layer) - 0.5) * 1.4
            h = 5.0 + layer * 1.0 + 5.0 * hashf(v, i, season, layer)
            lean = (hashf(i, season, v + 7, layer) - 0.5) * 4.0
            blade(cv, x, h, lean, col, 1.7, lean * 0.25)
    if season == 3:
        for i in range(4):
            cv.dot(-5 + i * 3, -8 - i % 2, hexc('#f0f4f0'))
    save(cv, f"tuft_{season}_{v}", outline=False)


def flower(c, v):
    cols = [hexc('#f2efe2'), hexc('#e8c630'), hexc('#8c5fc4'), hexc('#e07aa0')]
    cv = mk(12, 14)
    stem = hexc('#4f7a34')
    cv.paint([cv.cap((0, 0), (0.3, -7), 1.1)], stem)
    cv.paint([cv.ell(-1.8, -3, 1.6, 0.8, -0.6), cv.ell(1.8, -4, 1.6, 0.8, 0.6)], shade(stem, 1.15))
    col = cols[c]
    for a in range(5):
        ang = a / 5 * 2 * math.pi
        cv.paint([cv.ell(0.3 + 1.5 * math.cos(ang), -8 + 1.5 * math.sin(ang), 1.2, 1.2)], col)
    cv.paint([cv.ell(0.3, -8, 1.0, 1.0)], hexc('#d89a1c') if c != 1 else hexc('#a86a10'))
    save(cv, f"flower_{c}_{v}")


def fern(season):
    cv = mk(26, 18)
    cols = [hexc('#4f8a3a'), hexc('#43803a'), hexc('#a8883a'), hexc('#8a8470')]
    col = cols[season]
    for i, ang in enumerate([-70, -40, -10, 20, 50, 80]):
        a = math.radians(ang - 90)
        tip = (math.cos(a) * 10, math.sin(a) * 10 - 2)
        mid = (math.cos(a) * 5.5, math.sin(a) * 6 - 3)
        cv.paint([cv.cap((0, 0), mid, 1.6), cv.cap(mid, tip, 1.2)], shade(col, 0.9 + 0.08 * (i % 3)))
        for t in (0.4, 0.65, 0.9):
            p = (mid[0] + (tip[0] - mid[0]) * t, mid[1] + (tip[1] - mid[1]) * t)
            cv.paint([cv.cap(p, (p[0] + 1.6, p[1] + 0.8), 0.9), cv.cap(p, (p[0] - 1.6, p[1] + 0.8), 0.9)], shade(col, 1.12))
    save(cv, f"fern_{season}")


def bush(season):
    cv = mk(34, 26)
    greens = [hexc('#4f8a3a'), hexc('#3f7a34'), hexc('#a8742c'), hexc('#6e6a58')]
    col = greens[season]
    shadow(cv, 0, -1, 12, 3.2)
    blobs = [(-7, -7, 7, 5.5), (6, -7.5, 7, 5.8), (0, -11.5, 8, 6.5), (-3, -5, 6, 4.5), (4, -4.5, 6, 4)]
    if season == 3:
        # bare twigs with snow
        for i in range(9):
            a = math.radians(-160 + i * 17)
            cv.paint([cv.cap((0, -2), (math.cos(a) * 10, -2 + math.sin(a) * 11), 1.0)], hexc('#5a4634'))
        cv.paint([cv.ell(-3, -3, 6, 1.8), cv.ell(5, -3.5, 5, 1.6)], hexc('#e9eef0'))
    else:
        cv.paint([cv.ell(*b) for b in blobs], col, hi=[cv.ell(-2, -14, 6.5, 2.8), cv.ell(7, -10.5, 4, 1.8)],
                 lo=[cv.ell(0, -1.8, 12, 2.2)])
        for i in range(7):
            ex = (hashf(i, season, 3) - 0.5) * 14
            ey = -4 - hashf(i, season, 4) * 9
            cv.dot(ex, ey, shade(col, 1.35))
        if season == 1:
            for i in range(9):
                cv.paint([cv.ell((hashf(i, 1, 9) - 0.5) * 15, -4 - hashf(i, 2, 9) * 9, 0.9, 0.9)], hexc('#c8302c'))
        if season == 0:
            for i in range(6):
                cv.paint([cv.ell((hashf(i, 3, 9) - 0.5) * 14, -5 - hashf(i, 4, 9) * 8, 0.9, 0.9)], hexc('#f2eee2'))
    save(cv, f"bush_{season}")


def reed(season, v):
    cv = mk(16, 30)
    col = [hexc('#6a9a3c'), hexc('#5a8a34'), hexc('#a89040'), hexc('#8a8462')][season]
    for i in range(4):
        x = -4 + i * 2.7 + (hashf(i, v, season) - 0.5)
        h = 16 + 8 * hashf(i, v, 5)
        lean = (hashf(i, v, 6) - 0.5) * 3
        blade(cv, x, h, lean, shade(col, 0.9 + 0.1 * (i % 2)), 1.2)
        if i % 2 == 0:
            cv.paint([cv.ell(x + lean, -h + 3.0, 1.3, 3.0)], hexc('#6a4a2c'))
            cv.paint([cv.cap((x + lean, -h + 6.0), (x + lean, -h - 1.5), 0.6)], shade(col, 1.2))
    save(cv, f"reed_{season}_{v}")


def rock(v):
    cv = mk(26, 18)
    shadow(cv, 0, -1, 10, 2.8)
    cols = [hexc('#8a8a84'), hexc('#7e8078'), hexc('#928e86')]
    cv.paint([cv.ell(-3, -5, 7, 5), cv.ell(4, -4.5, 6, 4.2)] if v == 0 else [cv.ell(0, -5.5, 8.5, 5.2), cv.ell(-6, -3.2, 4, 3)] if v == 1 else
             [cv.ell(-5, -3.5, 5, 3.4), cv.ell(1, -5, 6, 4.6), cv.ell(7, -3, 3.8, 2.8)], cols[v],
             hi=[cv.ell(-2, -8, 6, 2.2)], lo=[cv.ell(0, -1.8, 10, 2.0)],
             extra=[([cv.ell(-4, -8, 3.5, 1.3)], hexc('#6a8a4a'))])
    save(cv, f"rock_{v}")


def log_():
    cv = mk(40, 18)
    shadow(cv, 0, -1, 17, 3)
    cv.paint([cv.cap((-14, -5), (13, -5.5), 7.2)], hexc('#7a5a3a'), hi=[cv.cap((-14, -7.6), (13, -8.0), 2.0)], lo=[cv.cap((-14, -2.6), (13, -3), 2.2)])
    cv.paint([cv.ell(14, -5.5, 3.2, 3.6)], hexc('#b08a58'), extra=[([cv.ell(14, -5.5, 1.4, 1.8)], hexc('#8a6638'))])
    cv.paint([cv.ell(-6, -9.5, 4, 1.3)], hexc('#5f8a3c'))
    save(cv, "log")


# ---------------------------------------------------------------- lot B: crops and beds
def crop(stage):
    cv = mk(14, 16)
    g = [hexc('#6a9a44'), hexc('#5a9040'), hexc('#4f8a3a'), hexc('#4f8a3a'), hexc('#bcd0d8')][stage]
    dk = shade(g, 0.72)
    if stage == 0:
        cv.paint([cv.ell(-1.8, -2.2, 1.9, 1.1, -0.5), cv.ell(1.8, -2.2, 1.9, 1.1, 0.5)], g)
        cv.paint([cv.cap((0, 0), (0, -1.8), 0.9)], dk)
    elif stage in (1, 4):
        for sx in (-1, 1):
            cv.paint([cv.ell(sx * 2.6, -4.6, 2.5, 1.7, sx * 0.6), cv.ell(sx * 1.5, -2.6, 2.1, 1.4, sx * 0.9)], g)
        cv.paint([cv.cap((0, 0), (0, -4), 1.0)], dk)
        cv.paint([cv.ell(0, -6.5, 1.8, 1.4)], shade(g, 1.15))
    else:
        for i, (x, y, r) in enumerate([(-3.5, -4, 2.6), (3.5, -4.5, 2.6), (0, -7.5, 3.0), (-2, -2.5, 2.4), (2.4, -2.2, 2.3)]):
            cv.paint([cv.ell(x, y, r, r * 0.85)], shade(g, 0.9 + 0.1 * (i % 3)), hi=[cv.ell(x - 0.6, y - 0.9, r * 0.6, r * 0.4)])
        cv.paint([cv.cap((0, 0), (0, -5), 1.0)], dk)
        if stage == 3:
            for x, y in [(-1.5, -9.6), (2.2, -8.8), (0.2, -11)]:
                cv.paint([cv.ell(x, y, 1.1, 1.1)], hexc('#f4f0e6'))
    save(cv, f"crop_{stage}", meta={"stage": stage})


def bed(kind):
    # kind 0 dry tilled soil, 1 wet, 2 snow-covered. Furrow ridges built from irregular clods.
    cv = mk(52, 24)
    soil = [hexc('#94754f'), hexc('#6a5640'), hexc('#dfe6e8')][kind]
    edge = [hexc('#4c3a28'), hexc('#32271d'), hexc('#a4aeb2')][kind]
    for row in range(4):
        y = -16 + row * 5
        x0 = -21 + row * 2
        cv.paint([cv.cap((x0 + 1, y + 3.2), (x0 + 43, y + 3.2), 3.2)], edge)
        for i in range(15):
            x = x0 + 1 + i * 2.9 + (hashf(row, i, kind) - 0.5) * 1.2
            r = 1.9 + 0.8 * hashf(i, row, 3)
            tone = 0.88 + 0.28 * hashf(row, i, 5)
            cv.paint([cv.ell(x, y + 1.6 - 0.6 * hashf(i, row, 8), r * 1.25, r)], shade(soil, tone),
                     hi=[cv.ell(x - 0.5, y + 0.6, r * 0.7, r * 0.4)])
    save(cv, f"bed_{kind}", outline=False, anchor=(26, 21))


# ---------------------------------------------------------------- lot C: objects and tools
def bucket(water):
    cv = mk(14, 14)
    shadow(cv, 0, -0.8, 5, 1.6)
    cv.paint([cv.poly([(-4.5, -8.5), (4.5, -8.5), (3.6, -0.6), (-3.6, -0.6)])], hexc('#9a7048'), hi=[cv.poly([(-4, -8), (-2.4, -8), (-2, -1.4), (-3.2, -1.4)])])
    cv.paint([cv.ell(0, -8.5, 4.5, 1.3)], hexc('#3e6e8a') if water else hexc('#4a3a2a'))
    cv.paint([cv.cap((-4, -5.5), (4, -5.5), 0.9), cv.cap((-3.7, -2.4), (3.7, -2.4), 0.9)], hexc('#6a6e72'))
    cv.paint([cv.cap((-4.4, -8.6), (0, -12.4), 0.7), cv.cap((0, -12.4), (4.4, -8.6), 0.7)], hexc('#6a6e72'))
    save(cv, f"bucket_{int(water)}")


def can():
    cv = mk(22, 16)
    shadow(cv, 0, -0.8, 7, 1.8)
    cv.paint([cv.poly([(-5, -9), (4, -9), (3.4, -1), (-4.4, -1)])], hexc('#6f8a9a'), hi=[cv.poly([(-4.5, -8.6), (-2.5, -8.6), (-2.5, -1.6), (-3.8, -1.6)])])
    cv.paint([cv.cap((4, -5), (9, -10), 1.4)], hexc('#6f8a9a'))
    cv.paint([cv.ell(9.5, -10.4, 1.7, 1.0)], hexc('#566e7c'))
    cv.paint([cv.cap((-4, -8), (-7.5, -4), 1.1), cv.cap((-7.5, -4), (-4, -2), 1.1)], hexc('#566e7c'))
    cv.paint([cv.ell(-0.6, -9, 3.5, 1.0)], hexc('#2e4a5a'))
    save(cv, "watering_can")


def crate():
    cv = mk(22, 20)
    shadow(cv, 0, -1, 9, 2.4)
    wood = hexc('#a07a4c')
    cv.paint([cv.poly([(-8, -13), (8, -13), (8, -1), (-8, -1)]), cv.poly([(-8, -13), (-5, -17), (11, -17), (8, -13)]), cv.poly([(8, -13), (11, -17), (11, -5), (8, -1)])],
             wood, hi=[cv.poly([(-8, -13), (-5, -17), (11, -17), (8, -13)])], lo=[cv.poly([(8, -13), (11, -17), (11, -5), (8, -1)])])
    for y in (-10, -6, -3):
        cv.paint([cv.cap((-8, y), (8, y), 0.8)], shade(wood, 0.72))
    cv.paint([cv.cap((-8, -13), (8, -1), 0.8), cv.cap((8, -13), (-8, -1), 0.8)], shade(wood, 0.8))
    save(cv, "crate")


def barrel(level):
    # cistern with a visible water level (0 empty .. 3 full)
    cv = mk(26, 32)
    shadow(cv, 0, -1, 10, 2.8)
    wood = hexc('#8a6240')
    cv.paint([cv.poly([(-8.5, -22), (8.5, -22), (9.2, -12), (8, -2), (-8, -2), (-9.2, -12)]), cv.ell(0, -2.2, 8.2, 2.2)], wood,
             hi=[cv.poly([(-8, -21), (-5, -21), (-5.6, -3), (-8, -3)])], lo=[cv.poly([(5, -21), (8.5, -21), (8, -3), (5.4, -3)])])
    for y in (-18.5, -7):
        cv.paint([cv.cap((-9, y), (9, y), 1.2)], hexc('#5c6064'))
    for x in (-3.5, 0.5, 4.5):
        cv.paint([cv.cap((x, -21), (x + 0.2, -3), 0.5)], shade(wood, 0.68))
    cv.paint([cv.ell(0, -22, 8.5, 2.6)], hexc('#3a2c1e'))
    if level > 0:
        cv.paint([cv.ell(0, -22, 7.2, 1.9)], [hexc('#4a7088'), hexc('#4a7e98'), hexc('#5a90a8')][min(level, 3) - 1])
    # gauge stripes on the barrel wall
    for i in range(3):
        cv.dot(10 - 20 + 19.2, -20 + i * 5, hexc('#c9b88e') if i < level else hexc('#3a2c1e'))
    save(cv, f"barrel_{level}")


def scarecrow():
    cv = mk(30, 40)
    shadow(cv, 0, -1, 7, 2)
    cv.paint([cv.cap((0, -1), (0, -26), 1.8)], hexc('#6a4a2c'))
    cv.paint([cv.cap((-11, -20), (11, -20), 1.8)], hexc('#6a4a2c'))
    cv.paint([cv.poly([(-5, -22), (5, -22), (6, -10), (-6, -10)])], hexc('#5a6a8a'), hi=[cv.poly([(-5, -22), (-2, -22), (-3, -10), (-6, -10)])])
    cv.paint([cv.poly([(-11, -20), (-6, -21), (-6, -17), (-12, -17)]), cv.poly([(11, -20), (6, -21), (6, -17), (12, -17)])], hexc('#5a6a8a'))
    cv.paint([cv.ell(0, -28, 4.2, 4.4)], hexc('#c8b070'), extra=[([cv.ell(-1.5, -28, 0.6, 0.6)], hexc('#2a1c10')), ([cv.ell(1.5, -28, 0.6, 0.6)], hexc('#2a1c10'))])
    cv.paint([cv.ell(0, -31.2, 7, 1.5), cv.poly([(-3.6, -31), (3.6, -31), (2.6, -37), (-2.6, -37)])], hexc('#6a4a2c'))
    for x in (-11.5, 11.5):
        cv.paint([cv.cap((x, -17), (x + (1 if x > 0 else -1), -13), 0.9)], hexc('#d0b050'))
    save(cv, "scarecrow")


def wheelbarrow():
    cv = mk(36, 22)
    shadow(cv, 0, -1, 12, 2.6)
    cv.paint([cv.poly([(-8, -12), (8, -12), (6, -5), (-6, -5)])], hexc('#7a5a3a'), hi=[cv.poly([(-8, -12), (8, -12), (7.4, -10), (-7.4, -10)])])
    cv.paint([cv.cap((6, -9), (16, -9), 1.2), cv.cap((-6, -7), (-14, -3), 1.2)], hexc('#6a4a2c'))
    cv.paint([cv.ell(9, -3.2, 3.4, 3.4)], hexc('#3a3a3c'), extra=[([cv.ell(9, -3.2, 1.2, 1.2)], hexc('#8a8a88'))])
    cv.paint([cv.cap((-6, -5), (-8, -1), 1.0), cv.cap((-6, -5), (-4, -1), 1.0)], hexc('#6a4a2c'))
    save(cv, "wheelbarrow")


def tool_rack():
    cv = mk(30, 34)
    shadow(cv, 0, -1, 10, 2)
    wood = hexc('#7a5a3a')
    cv.paint([cv.cap((-11, -2), (-11, -26), 1.6), cv.cap((11, -2), (11, -26), 1.6), cv.cap((-11, -24), (11, -24), 1.6), cv.cap((-11, -14), (11, -14), 1.4)], wood)
    # hoe, rake, sickle leaning on the rack
    cv.paint([cv.cap((-5, -2), (-4, -30), 1.0)], hexc('#9a7a4a'))
    cv.paint([cv.cap((-6.5, -30), (-1.5, -30), 1.2)], hexc('#6a6e72'))
    cv.paint([cv.cap((1, -2), (3, -30), 1.0)], hexc('#9a7a4a'))
    cv.paint([cv.cap((0, -29), (6, -29), 1.0)], hexc('#6a6e72'))
    for x in (0.4, 2.2, 4.0, 5.8):
        cv.paint([cv.cap((x, -29), (x, -26), 0.6)], hexc('#6a6e72'))
    cv.paint([cv.cap((8, -2), (8.4, -22), 0.9)], hexc('#9a7a4a'))
    cv.paint([cv.poly([(8, -22), (12, -24), (13, -21), (9, -20)])], hexc('#9aa0a4'))
    save(cv, "tool_rack")


def lantern():
    cv = mk(16, 30)
    shadow(cv, 0, -0.8, 4, 1.4)
    cv.paint([cv.cap((0, -1), (0, -22), 1.5), cv.cap((0, -22), (4.5, -22), 1.2)], hexc('#4a3a2a'))
    cv.paint([cv.poly([(2.4, -21), (6.6, -21), (6, -15.4), (3, -15.4)])], hexc('#f0c860'), hi=[cv.poly([(3.6, -20), (5.4, -20), (5.2, -16.4), (3.8, -16.4)])])
    cv.paint([cv.cap((2.2, -21.4), (6.8, -21.4), 0.9), cv.cap((3, -15.2), (6, -15.2), 0.9)], hexc('#2e2a24'))
    save(cv, "lantern", meta={"light": [5.0, -18.0]})


def glow():
    # soft radial gradient used by PointLight2D (not pixel art: it is light)
    size = 96
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    px = img.load()
    for y in range(size):
        for x in range(size):
            d = math.hypot((x + 0.5 - size / 2) / (size / 2), (y + 0.5 - size / 2) / (size / 2))
            a = max(0.0, 1.0 - d)
            a = a * a * (3 - 2 * a)
            px[x, y] = (255, 255, 255, int(255 * a))
    OUT.mkdir(parents=True, exist_ok=True)
    img.save(OUT / "glow.png")
    MAN["sprites"]["glow"] = {"file": "world_art/glow.png", "size": [size, size], "anchor": [size / 2, size / 2]}


def main():
    for s in range(4):
        for v in range(4):
            tuft(s, v)
        fern(s)
        bush(s)
        for v in range(2):
            reed(s, v)
    for c in range(4):
        for v in range(2):
            flower(c, v)
    for v in range(3):
        rock(v)
    log_()
    for st in range(5):
        crop(st)
    for k in range(3):
        bed(k)
    bucket(False)
    bucket(True)
    can()
    crate()
    for lv in range(4):
        barrel(lv)
    scarecrow()
    wheelbarrow()
    tool_rack()
    lantern()
    glow()
    (ROOT / "godot/data/world_art.json").write_text(json.dumps(MAN, indent=1))
    print("world art sprites:", len(MAN["sprites"]))


if __name__ == "__main__":
    main()
