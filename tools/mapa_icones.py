#!/usr/bin/env python3
"""M15 ícones do mapa: miniaturas PIXEL ART derivadas da arte PixelLab real do jogo (nada de círculos/triângulos/polígonos).
  construções: godot/art_pixellab/construcoes/<id>/<estado>.png (e as construções novas de m15/build)  -> data/map_icons/b_<id>_<estado>.png (maior lado 26)
  árvores: data/tree_art/tree_<tipo>_<estação>.png -> data/map_icons/tree_<tipo>_<estação>.png (altura 12); arbusto/pedra/flores de data/world_art
Redução por caixa com alfa binarizado; roda depois de paisagem_props.py."""
import json
from pathlib import Path
import numpy as np
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
OUT = DATA / "map_icons"; OUT.mkdir(exist_ok=True)
def shrink(im, maxside):
    bb = im.getchannel("A").getbbox()
    if bb: im = im.crop(bb)
    k = maxside / max(im.width, im.height)
    r = im.resize((max(3, round(im.width * k)), max(3, round(im.height * k))), Image.BOX)
    a = np.array(r); a[..., 3] = np.where(a[..., 3] >= 110, 255, 0)
    return Image.fromarray(a, "RGBA")
n = 0
for d in sorted((ROOT / "godot/art_pixellab/construcoes").iterdir()):
    if not d.is_dir(): continue
    for f in d.glob("*.png"):
        if f.stem.endswith(("_a", "_b", "_c")) and not f.stem.startswith("original"): continue
        shrink(Image.open(f).convert("RGBA"), 26).save(OUT / f"b_{d.name}_{f.stem}.png"); n += 1
for f in (ROOT / "godot/art_pixellab/m15/build").glob("*_v1.png"):
    shrink(Image.open(f).convert("RGBA"), 26).save(OUT / f"b_{f.stem[:-3]}_novo.png"); n += 1
for f in (DATA / "tree_art").glob("tree_*.png"):
    shrink(Image.open(f).convert("RGBA"), 13).save(OUT / f.name); n += 1
for nm in ["bush_0", "bush_1", "bush_2", "bush_3", "rock_0", "rock_1", "rock_2", "log"]:
    p = DATA / "world_art" / f"{nm}.png"
    if p.exists(): shrink(Image.open(p).convert("RGBA"), 7).save(OUT / f"{nm}.png"); n += 1
# chão sazonal reduzido por caixa a 1/4 (pixel perfeito: 384x196), base do mapa
for st in range(4):
    g = DATA / f"ground_s{st}.png"
    if g.exists():
        im = Image.open(g).convert("RGBA")
        im.resize((im.width // 4, im.height // 4), Image.BOX).save(OUT / f"ground_s{st}.png"); n += 1
# M16: região 2 (povoado): chão reduzido a 1/4 e miniaturas das construções dos lotes
for st in range(4):
    for rid in (1, 2, 3, 4):       # M17: pisos das 4 regiões (1 = propriedade com trilhas novas)
        g = DATA / f"ground{rid}_s{st}.png"
        if g.exists():
            im = Image.open(g).convert("RGBA")
            im.resize((im.width // 4, im.height // 4), Image.BOX).save(OUT / f"ground{rid}_s{st}.png"); n += 1
for nm in ["casa_vizinha", "comercio_helena", "oficina_tobias", "estabulo", "mercado_comunitario"]:
    p = DATA / "world_art" / f"x_{nm}.png"
    if p.exists(): shrink(Image.open(p).convert("RGBA"), 26).save(OUT / f"b_v_{nm}.png"); n += 1
# ícones de interface (PixelLab, 24 px pela régua de UI); balde/regador vêm dos equipamentos, "animal" da galinha aprovada
UI = {"egg": "ovo", "leaf": "alface", "seed": "semente", "grain": "saco_grao", "milk": "leite", "cheese": "queijo", "fish": "peixe", "wood": "lenha", "coin": "moeda",
      "jar": "conserva", "home": "casa_icone", "enxada": "enxada", "machado": "machado", "foice": "foice", "vara": "vara_pesca"}
UO = DATA / "ui_icons"; UO.mkdir(exist_ok=True)
for kind, nm in UI.items():
    p = ROOT / "godot/art_pixellab/m15/ui" / f"{nm}_v2.png"
    if not p.exists(): p = ROOT / "godot/art_pixellab/m15/ui" / f"{nm}_v1.png"
    if p.exists(): shrink(Image.open(p).convert("RGBA"), 24).save(UO / f"{kind}.png"); n += 1
for kind, nm in {"balde": "balde", "regador": "regador"}.items():
    p = ROOT / "godot/art_pixellab/m15/equip" / f"{nm}_v1.png"
    if p.exists(): shrink(Image.open(p).convert("RGBA"), 24).save(UO / f"{kind}.png"); n += 1
hen = DATA / "animal_pixellab/hen/walk_e_00.png"
if hen.exists(): shrink(Image.open(hen).convert("RGBA"), 24).save(UO / "animal.png"); n += 1
for nm, outn in (("placa_titulo", "placa"), ("moldura_painel", "moldura")):
    p = ROOT / "godot/art_pixellab/m15/ui" / f"{nm}_v1.png"
    if p.exists():
        im = Image.open(p).convert("RGBA"); bb = im.getchannel("A").getbbox()
        (UO / f"{outn}.png").write_bytes(b"") if False else (im.crop(bb) if bb else im).save(UO / f"{outn}.png"); n += 1
print("ícones do mapa e de interface:", n)
