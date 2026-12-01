#!/usr/bin/env python3
"""Gradação leve dos estados de construção gerados (0 créditos): <estado>_a.png -> <estado>.png (estados 'novos/reformados' são dessaturados para o verde-oliva do vale)."""
from pathlib import Path
from PIL import Image, ImageEnhance
ART = Path(__file__).resolve().parents[1] / "godot/art_pixellab/construcoes"
SAT = {"reparado": 0.72, "melhorada": 0.86, "reformado": 0.78}
for src in sorted(ART.glob("*/*_a.png")):
    estado = src.stem[:-2]
    im = Image.open(src).convert("RGBA")
    a = im.getchannel("A")
    rgb = ImageEnhance.Color(im.convert("RGB")).enhance(SAT.get(estado, 0.95))
    out = rgb.convert("RGBA"); out.putalpha(a)
    out.save(src.with_name(estado + ".png"))
    print(src.parent.name, estado)
