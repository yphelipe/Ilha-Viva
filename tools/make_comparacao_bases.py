"""Comparativos da rodada 3 (PT-BR): bases m/f em cena real, arte lado a lado e interior antes/depois."""
from pathlib import Path
from PIL import Image, ImageDraw
import json
R = Path(__file__).resolve().parents[1]
out = R / "qa/m06/evidencias"; out.mkdir(parents=True, exist_ok=True)
D = R / "godot/data"; P = R / "godot/art_pixellab"
BG = (111, 138, 74, 255)
# 1) arte lado a lado: herói antigo | v2 (reprovado) | base masculina | base feminina (4 direções cada, 4x)
field = json.loads((D / "field.json").read_text())
def old(d, i=0):
    f = field["hero_atlas"]["idle"][d][i]
    im = Image.open(D / field["hero_images"][f["id"]]).convert("RGBA")
    return im.resize((round(im.width * .45), round(im.height * .45)), Image.LANCZOS)
hb = json.loads((D / "hero_bases.json").read_text())
rows = [("Herói antigo (36 px) - referência de volume e perspectiva", [old(d) for d in ("down", "right", "up", "left")]),
        ("Protagonista v2 (REPROVADO)", [Image.open(D / "hero_pixellab" / f"hp_walk_{d}_00.png").convert("RGBA") for d in ("south", "east", "north", "west")]),
        ("Base masculina candidata (38 px, estática)", [Image.open(D / hb["bases"]["masc"]["frames"][d]["file"]).convert("RGBA") for d in ("south", "east", "north", "west")]),
        ("Base feminina candidata (38 px, estática)", [Image.open(D / hb["bases"]["fem"]["frames"][d]["file"]).convert("RGBA") for d in ("south", "east", "north", "west")])]
k = 5; cw = 56 * k; ch = 56 * k + 24
sheet = Image.new("RGBA", (cw * 4, ch * len(rows)), BG); dr = ImageDraw.Draw(sheet)
for r, (label, ims) in enumerate(rows):
    dr.text((6, r * ch + 4), label, fill=(255, 255, 255, 255))
    for i, im in enumerate(ims):
        b = im.getchannel("A").getbbox(); im = im.crop(b)
        big = im.resize((im.width * k, im.height * k), Image.NEAREST)
        sheet.alpha_composite(big, (i * cw + (cw - big.width) // 2, r * ch + 24 + (56 * k - big.height)))
sheet.save(out / "bases_comparativo_arte.png")
# 2) bases em cena real (fila + porta + presets)
imgs = []
for n, lab in (("bases_fila_zoom", "Fila em cena real: herói antigo no centro; bases masculina (esq.) e feminina (dir.) nas 4 direções; animais para escala"),
               ("bases_porta_zoom", "Bases e herói antigo ao lado da porta da casa (altura da porta ~41 px)"),
               ("bases_presets_zoom", "Seis presets recoloridos por máscara de material (corpo-base por apresentação; sem manchas)")):
    im = Image.open(R / "dist/m06/bases" / f"{n}.png").convert("RGB")
    c = Image.new("RGB", (im.width, im.height + 22), (20, 24, 18)); ImageDraw.Draw(c).text((6, 4), lab, fill=(240, 230, 190)); c.paste(im, (0, 22)); imgs.append(c)
s = Image.new("RGB", (imgs[0].width, sum(i.height for i in imgs)), (20, 24, 18)); y = 0
for i in imgs:
    s.paste(i, (0, y)); y += i.height
s.save(out / "bases_em_cena_real.png")
# 3) interior antes x depois (mesma ação de captura: hero no centro da casa)
a = Image.open(R / "qa/m05/evidencias/interior_casa.png").convert("RGB"); b = Image.open(R / "dist/m06/capturas/interior_casa.png").convert("RGB")
c = Image.new("RGB", (a.width * 2 + 8, a.height + 24), (20, 24, 18)); d = ImageDraw.Draw(c)
d.text((6, 5), "ANTES (M05): mobília minúscula, piso quase vazio", fill=(240, 230, 190)); d.text((a.width + 14, 5), "DEPOIS (M06): mobília PixelLab na escala, layout por footprint", fill=(240, 230, 190))
c.paste(a, (0, 24)); c.paste(b, (a.width + 8, 24)); c.save(out / "interior_antes_depois.png")
print("ok")
