"""Conjunto de corpos próprios dos moradores (M09.2): redimensiona ao mesmo fator do protagonista (hero_anim.bodies.masc.scale),
ancora nos pés, espelha oeste e usa as rotações estáticas como repouso. Saída: godot/data/moradores_corpos.json + godot/data/moradores_corpos/<id>/.
uso: python3 tools/moradores_sets.py"""
import json, sys, shutil, statistics
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import pixellab_post as post
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab/moradores"
DATA = ROOT / "godot/data"
IDS = ["helena", "tobias", "clara"]

def build():
    ha = json.loads((DATA / "hero_anim.json").read_text())["bodies"]["masc"]
    sc = float(ha["scale"])
    tmpl = ha["atlas"]["walk"]["right"]
    cum, cyc = tmpl[0]["cum"], tmpl[0]["cyc"]
    out = {"schema": "m09-moradores-corpos-v1", "scale": sc, "bodies": {}}
    for rid in IDS:
        if not (ART / rid / "walk8").exists():
            continue
        dst = DATA / "moradores_corpos" / rid
        if dst.exists():
            shutil.rmtree(dst)
        dst.mkdir(parents=True)
        char_dir = sorted((ART / rid).glob("char_s*"))[0]
        pal_src = sorted((ART / rid / "walk8").glob("east_*.png")) + sorted(char_dir.glob("east.png"))
        pal = post._palette(pal_src, 40)
        images, atlas = {}, {"walk": {}, "idle": {}}
        names = {"right": "east", "down": "south", "up": "north"}
        meta = {}
        def put(fid, src_im):
            im = post._shrink(src_im.convert("RGBA"), sc, pal)
            p = dst / f"{fid}.png"
            im.save(p)
            b = im.getchannel("A").point(lambda a: 255 if a > 100 else 0).getbbox()
            images[fid] = f"moradores_corpos/{rid}/{fid}.png"
            meta[fid] = (im.width, im.height, b)
        for d, key in names.items():
            for i in range(8):
                put(f"mc_{rid}_walk_{key}_{i:02}", Image.open(ART / rid / "walk8" / f"{key}_{i:02}.png"))
            put(f"mc_{rid}_idle_{key}", Image.open(char_dir / f"{key}.png"))
        put(f"mc_{rid}_idle_west", Image.open(char_dir / "west.png"))
        floor = statistics.median([m[2][3] for k, m in meta.items() if "walk" in k]) - 1
        def entry(fid, mirror=False, extra=None):
            w, h, b = meta[fid]
            e = {"id": fid, "w": w, "h": h, "ax": w / 2.0, "ay": float(floor), "mirror": mirror, "s": 1.0}
            if extra:
                e.update(extra)
            return e
        for d, key in names.items():
            atlas["walk"][d] = [entry(f"mc_{rid}_walk_{key}_{i:02}", False, {"cyc": cyc, "cum": cum}) for i in range(8)]
            atlas["idle"][d] = [entry(f"mc_{rid}_idle_{key}")]
        atlas["walk"]["left"] = [entry(f"mc_{rid}_walk_east_{i:02}", True, {"cyc": cyc, "cum": cum}) for i in range(8)]
        atlas["idle"]["left"] = [entry(f"mc_{rid}_idle_west")]
        out["bodies"][rid] = {"atlas": atlas, "images": images, "floor": floor}
    (DATA / "moradores_corpos.json").write_text(json.dumps(out, indent=1))
    return list(out["bodies"])

if __name__ == "__main__":
    print("moradores_corpos:", build())
