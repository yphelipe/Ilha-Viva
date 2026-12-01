"""Builds the PixelLab hero set (godot/data/hero_pixellab.json + frames) in the same atlas format as field.json hero_atlas.
Only walk/run/idle are replaced; other actions keep the temporary old frames (merged in vale.gd). Post-step documented in
tools/pixellab_post.py (box downscale + palette snap), scale 0.72 so the figure is ~36 px like the previous hero."""
import hashlib, json, shutil, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_post as post
import appearance_masks as am
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab/hero"
DATA = ROOT / "godot/data"
DIRMAP = {"down": "south", "left": "west", "right": "east", "up": "north"}
SRC = {"walk": "v2_walk8", "run": "v2_run8"}      # protagonista v2 (corpo largo), oeste = espelho do leste
TARGET_H = json.loads((ROOT / "godot/design/escala_referencia_m06.json").read_text())["alvos_px"]["protagonista"][1]
CYCLE = {"walk": 24.0, "run": 44.0}   # px por ciclo: corrida = medido (44); caminhada medida 16 px daria 5 ciclos/s a 82 px/s (frenético) -> compromisso visual 24 px, documentado


def _fig_height(sub):
    hs = []
    for f in sorted((ART / sub).glob("east_*.png")):
        b = Image.open(f).convert("RGBA").getchannel("A").point(lambda a: 255 if a > 127 else 0).getbbox()
        hs.append(b[3] - b[1])
    hs.sort()
    return hs[len(hs) // 2]


def build():
    if not (ART / SRC["walk"]).exists():
        return
    scale = round(TARGET_H / _fig_height(SRC["walk"]), 4)
    dest = DATA / "hero_pixellab"
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    atlas, images, masks, pairs = {"walk": {}, "run": {}, "idle": {}}, {}, {}, []
    for action, sub in SRC.items():
        pdir = post.process("hero", sub, "post_" + sub, scale, ("east", "south", "north"), True, False, None, None)
        for d, key in DIRMAP.items():
            files = sorted((ART / pdir).glob(f"{key}_*.png"))
            ims = [Image.open(f).convert("RGBA") for f in files]
            floor = max(im.getchannel("A").getbbox()[3] for im in ims)   # linha de chão comum por direção
            seq = []
            for i, (f, im) in enumerate(zip(files, ims)):
                fid = f"hp_{action}_{key}_{i:02}"
                shutil.copy2(f, dest / f"{fid}.png")
                images[fid] = f"hero_pixellab/{fid}.png"
                mk = am.mask_for(im)
                am.save_mask(mk, dest / f"mask_{fid}.png")
                masks[fid] = f"hero_pixellab/mask_{fid}.png"
                pairs.append((im, mk))
                seq.append({"id": fid, "w": im.width, "h": im.height, "ax": im.width / 2.0, "ay": float(floor), "mirror": False, "s": 1.0, "cyc": CYCLE[action]})
            atlas[action][d] = seq
            if action == "walk":
                atlas["idle"][d] = [seq[0]]
    (DATA / "hero_pixellab.json").write_text(json.dumps({"schema": 2, "scale": scale, "atlas": atlas, "images": images, "masks": masks, "materials": am.materials_summary(pairs)}))
    # o preset M2 É a arte original: as cores-base medidas nas máscaras alimentam o catálogo (ids do M2)
    cp = ROOT / "godot/design/appearance_catalog.json"
    cat = json.loads(cp.read_text())
    m2 = next(x for x in cat["presets"] if x["id"] == "M2")
    base = am.materials_summary(pairs)
    for mat, key in (("pele", "pele"), ("cabelo", "cabelo"), ("jaqueta", "jaqueta"), ("camisa", "camisa"), ("calca", "calca"), ("botas", "botas")):
        for e in cat["paletas"][mat]:
            if e["id"] == m2[key]:
                e["rgb"] = base[mat]["base"]
    cp.write_text(json.dumps(cat, indent=1, ensure_ascii=False))
    print("hero_pixellab v2: escala", scale, {a: {d: len(s) for d, s in v.items()} for a, v in atlas.items()})


if __name__ == "__main__":
    build()
