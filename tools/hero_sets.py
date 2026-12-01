"""Builds the PixelLab hero set (godot/data/hero_pixellab.json + frames) in the same atlas format as field.json hero_atlas.
Only walk/run/idle are replaced; other actions keep the temporary old frames (merged in vale.gd). Post-step documented in
tools/pixellab_post.py (box downscale + palette snap), scale 0.72 so the figure is ~36 px like the previous hero."""
import hashlib, json, shutil, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_post as post
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab/hero"
DATA = ROOT / "godot/data"
DIRMAP = {"down": "south", "left": "west", "right": "east", "up": "north"}
SCALE = 0.72
CYCLE = {"walk": 28.0, "run": 48.0}   # px per full cycle, measured by pixellab_gait_measure on the scaled east frames


def build():
    if not (ART / "walk8").exists():
        return
    dest = DATA / "hero_pixellab"
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    atlas, images = {"walk": {}, "run": {}, "idle": {}}, {}
    for action, sub in (("walk", "walk8"), ("run", "run8")):
        pdir = post.process("hero", sub, "post_" + sub, SCALE, tuple(DIRMAP.values()), False, False, None, "walk8" if False else None)
        for d, key in DIRMAP.items():
            files = sorted((ART / "_post" / ("post_" + sub)).glob(f"{key}_*.png")) if False else sorted((ART / pdir).glob(f"{key}_*.png"))
            ims = [Image.open(f).convert("RGBA") for f in files]
            floor = max(im.getchannel("A").getbbox()[3] for im in ims)   # common ground line per direction
            seq = []
            for i, (f, im) in enumerate(zip(files, ims)):
                fid = f"hp_{action}_{key}_{i:02}"
                out = dest / f"{fid}.png"
                shutil.copy2(f, out)
                images[fid] = f"hero_pixellab/{fid}.png"
                seq.append({"id": fid, "w": im.width, "h": im.height, "ax": im.width / 2.0, "ay": float(floor), "mirror": False, "s": 1.0, "cyc": CYCLE[action]})
            atlas[action][d] = seq
            if action == "walk":
                atlas["idle"][d] = [seq[0]]
    (DATA / "hero_pixellab.json").write_text(json.dumps({"schema": 1, "scale": SCALE, "atlas": atlas, "images": images}))
    print("hero_pixellab:", {a: {d: len(s) for d, s in v.items()} for a, v in atlas.items()})


if __name__ == "__main__":
    build()
