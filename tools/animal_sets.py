"""Builds the art-set manifests used by the animal locomotion driver (animal.gd / rig_db.gd).
  approved : Campo 20 approved frames, E view only (W by mirror), stride CALIBRATED from measured
             foot contact (tools/pixellab_gait_measure.py) -> distance-driven, no fixed 4 px/frame
  pixellab : candidate art from godot/art_pixellab (E/W/S/N where approved for use), same calibration
The procedural M05 rig stays in animal_rig.json as non-definitive art.
Run after tools/import_campo20_godot.py and tools/animal_rig.py:  python tools/animal_sets.py"""
import sys
sys.path.insert(0, str(__import__("pathlib").Path(__file__).parent))
import json, shutil, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pixellab_gait_measure import measure, feet_clusters  # noqa: E402
from PIL import Image  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
ART = ROOT / "godot/art_pixellab"
rig = json.loads((DATA / "animal_rig.json").read_text())["species"]
FIELD = json.loads((DATA / "field.json").read_text())
PHYS = {k: {x: rig[k][x] for x in ("accel", "brake", "turn", "shadow")} for k in rig}
PHYS["cardinal"] = {"accel": 420.0, "brake": 760.0, "turn": 12.0, "shadow": [5, 1.6]}
PHYS["chick"] = {"accel": 300.0, "brake": 600.0, "turn": 12.0, "shadow": [4, 1.2]}
# Minimum stride per cycle (px) that keeps the natural cadence <= ~4 Hz at the nominal speed.
MIN_D = {"fox": 16.0, "cow": 18.0, "rabbit": 11.0, "hen": 9.0, "rooster": 10.0, "squirrel": 11.0, "cardinal": 8.0, "chick": 5.0}
F = {"fox": {"walk": 3.2, "run": 4.6}, "cow": {"walk": 2.0}, "rabbit": {"walk": 3.4}, "hen": {"walk": 3.0},
     "rooster": {"walk": 3.0}, "squirrel": {"walk": 3.8}, "cardinal": {"walk": 4.2}, "chick": {"walk": 3.8}}


CAD_MAX = 6.0
CFG_OVERRIDE = {}


def feet_info(path, floor):
    im = Image.open(path).convert("RGBA")
    xs, fl = feet_clusters(im, 3, floor)
    return [[round(x, 2), floor, True] for x in xs]


def gait_feet(files, floor, delta):
    """Per frame: [x, floor, planted]. A foot is planted when it moves backwards (stance) by roughly
    the measured per-frame ground speed between this frame and the next."""
    cl = [feet_clusters(Image.open(f).convert("RGBA"), 3, floor)[0] for f in files]
    n = len(files)
    out = []
    for i in range(n):
        nxt = cl[(i + 1) % n]
        row = []
        for x in cl[i]:
            planted = False
            if nxt:
                nb = min(nxt, key=lambda y: abs(y - x))
                sh = nb - x
                planted = -1.6 * max(delta, 0.8) <= sh <= -0.35 * max(delta, 0.8)
            row.append([round(x, 2), floor, planted])
        out.append(row)
    return out


def bands(kind, gaits):
    names = sorted(gaits, key=lambda g: gaits[g]["f"])
    nominal = {g: gaits[g]["D"] * gaits[g]["f"] for g in names}
    for i, g in enumerate(names):
        lo = 0.0 if i == 0 else (nominal[names[i - 1]] + nominal[g]) / 2
        hi = (nominal[g] + nominal[names[i + 1]]) / 2 if i + 1 < len(names) else nominal[g] * (2.0 if len(names) == 1 else 1.7)
        gaits[g]["vmin"], gaits[g]["vmax"] = round(lo, 1), round(hi, 1)
    # limite de cadência: a marcha não pode passar de CAD_MAX ciclos/s; o excedente passa para a marcha seguinte
    for i, g in enumerate(names[:-1]):
        cap = CAD_MAX * gaits[g]["D"]
        if gaits[g]["vmax"] > cap:
            gaits[g]["vmax"] = round(cap, 1)
            gaits[names[i + 1]]["vmin"] = round(cap, 1)


def build_set(name, species):
    out = {"schema": 2, "note": f"art set '{name}'", "species": {}}
    dest_root = DATA / f"animal_{name}"
    if dest_root.exists():
        shutil.rmtree(dest_root)
    for kind, spec in species.items():
        dest = dest_root / kind
        dest.mkdir(parents=True, exist_ok=True)
        sample = Image.open(spec["gaits"][next(iter(spec["gaits"]))]["e"][0]).convert("RGBA")
        w, h = sample.size
        entry = {"cell": [w, h], "anchor": [w / 2.0, h - 2], "anchors": {}, "gaits": {}, "clips": {}, "dirs": spec["dirs"], **PHYS[kind]}
        floors = {}      # linha de chão por direção (as vistas podem ter tamanhos de quadro diferentes)
        for g, gs in spec["gaits"].items():
            for d, files in gs.items():
                for f in files:
                    im = Image.open(f).convert("RGBA")
                    floors[d] = max(floors.get(d, 0), feet_clusters(im, 3)[1])
        floor = floors.get("e", max(floors.values()))
        entry["anchor"] = [w / 2.0, float(floor + 1)]
        for g, gs in spec["gaits"].items():
            gm = measure(gs["e"])
            measured = round(gm["D_px"], 2) if gm else 0.0
            D = max(MIN_D[kind] if name == "approved" else 6.0, measured)
            ov = (CFG_OVERRIDE.get(kind, {}).get("D_override") or {}).get(g) if name == "pixellab" else None
            if ov:
                D = float(ov)
            gentry = {"D": D, "D_measured": measured, "N": len(gs["e"]), "f": F[kind][g], "measured_samples": gm["samples"] if gm else 0}
            for d, files in gs.items():
                frames = []
                m_d = measure(files)
                delta = (m_d["delta_px_per_frame"] if m_d else 1.5)
                feet = gait_feet(files, floors[d], delta)
                for i, f in enumerate(files):
                    p = dest / f"{g}_{d}_{i:02}.png"
                    shutil.copy2(f, p)
                    frames.append({"file": f"animal_{name}/{kind}/{p.name}", "feet": feet[i]})
                gentry[d] = frames
            entry["gaits"][g] = gentry
        bands(kind, entry["gaits"])
        for cname, cd in spec["clips"].items():
            frames = []
            for i, f in enumerate(cd):
                p = dest / f"{cname}_{i:02}.png"
                shutil.copy2(f, p)
                frames.append({"file": f"animal_{name}/{kind}/{p.name}", "feet": feet_info(f, floors.get({"w": "w", "s": "s", "n": "n"}.get(cname.rsplit("_", 1)[-1] if "_" in cname else "e", "e"), floor))})
            entry["clips"][cname] = frames
        # per-direction horizontal centre: mean alpha centroid over the first gait cycle
        for d in spec["dirs"]:
            g0 = entry["gaits"][next(iter(entry["gaits"]))]
            xs = []
            for fr in g0.get(d, g0["e"]):
                im = Image.open(DATA / fr["file"]).convert("RGBA")
                a = im.getchannel("A").load()
                tot = sum(a[x, y] for y in range(im.height) for x in range(im.width))
                if tot:
                    xs.append(sum(x * a[x, y] for y in range(im.height) for x in range(im.width)) / tot)
            entry["anchors"][d] = [round(sum(xs) / len(xs), 2) if xs else w / 2.0, float(floors.get(d, floor) + 1)]
        out["species"][kind] = entry
    (DATA / f"animal_{name}.json").write_text(json.dumps(out, indent=1))
    return out


def approved():
    sp = {}
    for kind in ["fox", "rabbit", "cow", "hen", "rooster", "squirrel", "cardinal"]:
        base = DATA / "animal_frames" / kind
        clipsrc = FIELD["animal_clips"][kind]
        walk = sorted(base.glob("walk_*.png"))
        gaits = {"walk": {"e": walk}}
        clips = {"idle": sorted(base.glob("idle_*.png"))[:1]}
        for a in ("eat", "alert", "stalk", "pounce", "rest", "sleep"):
            fs = sorted(base.glob(f"{a}_*.png"))
            if fs:
                clips[a] = fs
        sp[kind] = {"gaits": gaits, "clips": clips, "dirs": ["e"]}
    return sp


def pixellab(cfg):
    import pixellab_post as post
    sp = {}
    for kind, c in cfg.items():
        # derived sets: {"post": {name: {src, scale, dirs, mirror_west, drop_first, blue_to}}}; resolved before globbing
        for name, o in c.get("post", {}).items():
            if o.get("escala_de"):      # mesmo fator de outro clipe da espécie (sem salto de tamanho entre andar, comer e descansar)
                ref=json.loads((ART / kind / "_post" / o["escala_de"] / "manifest.json").read_text())
                o = dict(o, scale=float(ref["scale"]))
            elif o.get("alvo"):          # escala vinda da régua única (design/escala_referencia_m06.json), nunca manual
                o = dict(o, target_len=json.loads((ROOT / "godot/design/escala_referencia_m06.json").read_text())["alvos_px"][o["alvo"]][0])
            post.process(kind, o["src"], name, o.get("scale", 1.0), tuple(o.get("dirs", ["east"])), o.get("mirror_west", False),
                         o.get("drop_first", False), o.get("blue_to"), o.get("palette_from"), o.get("target_len"), o.get("target_h"), o.get("soften", False), o.get("mirror_east", False), o.get("modo", "media"))
        gaits, clips = {}, {}
        for g, adir in c["gaits"].items():
            gaits[g] = {}
            for d, key in (("e", "east"), ("w", "west"), ("s", "south"), ("n", "north")):
                sub = adir.get(key) if isinstance(adir, dict) else adir
                if not sub:
                    continue
                fs = sorted((ART / kind / sub).glob(f"{key}_*.png"))
                if g in c.get("drop_first", []) and len(fs) > 8:
                    fs = fs[1:]          # pixminimax returns the initial pose as frame 0
                if fs and key in c.get("dirs_ok", ["east", "west", "south", "north"]):
                    gaits[g][d] = fs
            # a missing approved vertical view falls back to the side view (never a rejected one)
        clips = {}
        for canon, spec in c.get("clips_map", {}).items():
            for d, key in (("", "east"), ("_w", "west"), ("_s", "south"), ("_n", "north")):
                fs = sorted((ART / kind / spec).glob(f"{key}_*.png"))
                if fs and key in c.get("dirs_ok", ["east", "west", "south", "north"]):
                    clips[canon + d] = fs
        if c.get("idle"):
            for d, key in (("", "east"), ("_w", "west"), ("_s", "south"), ("_n", "north")):
                fs = sorted((ART / kind / c["idle"]).glob(f"{key}_*.png"))[:1]
                if fs and key in c.get("dirs_ok", ["east", "west", "south", "north"]):
                    clips["idle" + d] = fs
        if c.get("idle_frame"):
            sub, idx = c["idle_frame"]
            for d, key in (("", "east"), ("_w", "west")):
                fs = sorted((ART / kind / sub).glob(f"{key}_*.png"))[idx:idx + 1]
                if fs and ("idle" + d) not in clips:
                    clips["idle" + d] = fs
        sp[kind] = {"gaits": gaits, "clips": clips, "dirs": [d for d, k in (("e", "east"), ("w", "west"), ("s", "south"), ("n", "north")) if k in c.get("dirs_ok", ["east", "west", "south", "north"])]}
    return sp


if __name__ == "__main__":
    a = build_set("approved", approved())
    print("approved:", {k: (v["gaits"]["walk"]["D"], v["gaits"]["walk"]["N"]) for k, v in a["species"].items()})
    cfgp = ART / "pixellab_sets.json"
    if cfgp.exists():
        prom = ART / "promoted.json"
        (DATA / "art_promoted.json").write_text(prom.read_text() if prom.exists() else "{}")
        _cfg = json.loads(cfgp.read_text())
        CFG_OVERRIDE.update(_cfg)
        p = build_set("pixellab", pixellab(_cfg))
        print("pixellab:", {k: {g: (x["D"], x["vmin"], x["vmax"]) for g, x in v["gaits"].items()} for k, v in p["species"].items()})
    import hero_sets
    hero_sets.build()
    import bases_sets
    bases_sets.build()
    import bases_anim_sets
    bases_anim_sets.build()
    import moradores_sets
    moradores_sets.build()
    import interiores_sets
    interiores_sets.build()
    import aparencia_camadas
    aparencia_camadas.build()
