"""M05 comparison sheets. Usage: python tools/make_comparisons.py <m04_captures_dir> <m05_captures_dir> <out_dir>
 1) scene before/after (M04 CI captures vs M05 captures) ; 2) approved Campo 20 walk frames vs
 M05 rig gait frames per species, same scale, nearest-neighbour."""
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
old, new, out = (Path(a) for a in sys.argv[1:4])
out.mkdir(parents=True, exist_ok=True)
for name in ["01_manha_primavera", "04_noite", "06_outono", "07_inverno_neve"]:
    a, b = Image.open(old / f"{name}.png").convert("RGB"), Image.open(new / f"{name}.png").convert("RGB")
    sheet = Image.new("RGB", (a.width * 2 + 8, a.height + 26), (20, 24, 18))
    d = ImageDraw.Draw(sheet)
    d.text((8, 6), "M04 (CI)", fill=(240, 230, 190))
    d.text((a.width + 16, 6), "M05", fill=(240, 230, 190))
    sheet.paste(a, (0, 26))
    sheet.paste(b, (a.width + 8, 26))
    sheet.save(out / f"comparativo_cenario_{name}.png")
man = json.loads((ROOT / "godot/data/animal_rig.json").read_text())
rows = []
for kind, S in (("fox", 4), ("rabbit", 5), ("cow", 3), ("hen", 5), ("rooster", 5), ("squirrel", 5)):
    appr = sorted((ROOT / f"godot/data/animal_frames/{kind}").glob("walk_*.png"))
    sp = man["species"][kind]
    first = sorted(sp["gaits"], key=lambda g: sp["gaits"][g]["vmin"])[0]
    rig = [ROOT / "godot/data" / f["file"] for f in sp["gaits"][first]["e"]]
    ims = [Image.open(p).convert("RGBA") for p in appr] + [None] + [Image.open(p).convert("RGBA") for p in rig]
    w = max(i.width for i in ims if i) * S
    h = max(i.height for i in ims if i) * S
    row = Image.new("RGBA", (len(ims) * w, h + 18), (111, 138, 74, 255))
    d = ImageDraw.Draw(row)
    d.text((4, 2), f"{kind}: aprovado (esq.) x rig M05 '{first}' (dir.)", fill=(255, 255, 255, 255))
    for i, im in enumerate(ims):
        if im:
            row.alpha_composite(im.resize((im.width * S, im.height * S), Image.NEAREST), (i * w, 18))
    rows.append(row)
W = max(r.width for r in rows)
sheet = Image.new("RGBA", (W, sum(r.height for r in rows)), (111, 138, 74, 255))
y = 0
for r in rows:
    sheet.alpha_composite(r, (0, y))
    y += r.height
sheet.save(out / "comparativo_sprites_animais.png")
print("comparisons written", out)
