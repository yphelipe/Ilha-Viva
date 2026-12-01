"""Comparativos M06: cenário antes (M05) x depois (M06) e sprites antigos x PixelLab. Uso: python tools/make_comparisons_m06.py"""
from PIL import Image, ImageDraw
from pathlib import Path
R = Path(__file__).resolve().parents[1]
out = R / "qa/m06/evidencias"; out.mkdir(parents=True, exist_ok=True)
for name in ["01_manha_primavera", "raposa_01", "04_noite"]:
    a = Image.open(R / "qa/m05/evidencias" / f"{name}.png").convert("RGB"); b = Image.open(R / "dist/m06/capturas" / f"{name}.png").convert("RGB")
    s = Image.new("RGB", (a.width * 2 + 8, a.height + 26), (20, 24, 18)); d = ImageDraw.Draw(s)
    d.text((8, 6), "ANTES (M05, arte antiga)", fill=(240, 230, 190)); d.text((a.width + 16, 6), "DEPOIS (M06: protagonista, raposa e vaca PixelLab)", fill=(240, 230, 190))
    s.paste(a, (0, 26)); s.paste(b, (a.width + 8, 26)); s.save(out / f"antes_depois_{name}.png")
def row(label, old, new, k=4):
    ims = [Image.open(f).convert("RGBA") for f in old + new]
    w = max(i.width for i in ims) * k; h = max(i.height for i in ims) * k
    r = Image.new("RGBA", (w * len(ims) + 30, h + 18), (111, 138, 74, 255)); ImageDraw.Draw(r).text((4, 2), label, fill=(255, 255, 255, 255)); x = 0
    for i, im in enumerate(ims):
        if i == len(old): x += 30
        r.alpha_composite(im.resize((im.width * k, im.height * k), Image.NEAREST), (x, 18)); x += w
    return r
D = R / "godot/data"; P = R / "godot/art_pixellab"
rows = [row("Raposa: antiga (esq.) x PixelLab (dir.)", sorted((D / "animal_frames/fox").glob("walk_0*.png"))[:4], sorted((P / "fox/_post/walk_e").glob("east_0[0-7].png"))[::2]),
        row("Vaca: antiga (esq.) x PixelLab (dir.)", sorted((D / "animal_frames/cow").glob("walk_0*.png"))[:4], sorted((P / "cow/_post/walk_e").glob("east_0[0-7].png"))[::2])]
W = max(r.width for r in rows); sheet = Image.new("RGBA", (W, sum(r.height for r in rows)), (111, 138, 74, 255)); y = 0
for r in rows: sheet.alpha_composite(r, (0, y)); y += r.height
sheet.save(out / "comparativo_sprites_antigo_x_pixellab.png")
