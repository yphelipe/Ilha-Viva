"""Prancha tecnica dos corpos (M18): frente/lado/costas alinhados na MESMA linha de base, com linhas guia (topo, ombro, quadril, base) e eixo do pivo.
Uso: prancha_corpos_m18.py <saida.png> [pacote hero_anim.json] [--zoom N]"""
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
out = Path(sys.argv[1])
pack = Path(sys.argv[2]) if len(sys.argv) > 2 and not sys.argv[2].startswith("--") else DATA / "hero_anim.json"
Z = int(sys.argv[sys.argv.index("--zoom") + 1]) if "--zoom" in sys.argv else 5
ha = json.loads(pack.read_text())
order = [k for k in ("masc", "fem", "masc_robusto", "masc_esguio", "fem_robusta", "fem_esguia") if k in ha["bodies"]]
CW, CH = 56, 64
BASE = 56
sheet = Image.new("RGBA", (CW * 3 * len(order) // 2 + 8, CH * 2 * Z + 8), (111, 138, 74, 255)) if False else None
cols = 3
rows = (len(order) + 2) // 3
W = (CW * 3) * cols
sheet = Image.new("RGBA", (W, CH * rows), (60, 74, 46, 255))
d = ImageDraw.Draw(sheet)
for i, key in enumerate(order):
    r, c = divmod(i, cols)
    ox, oy = c * CW * 3, r * CH
    b = ha["bodies"][key]
    for j, dk in enumerate(("down", "right", "up")):
        f = b["atlas"]["walk"][dk][0]
        im = Image.open(DATA / b["images"][f["id"]]).convert("RGBA")
        px = ox + j * CW + CW // 2 - int(round(f["ax"]))          # pivo alinhado ao centro da celula
        py = oy + BASE - int(round(f["ay"]))                       # pe alinhado a linha de base
        sheet.alpha_composite(im, (px, py))
    for yy, cor in ((BASE - 38, (255, 255, 255, 90)), (BASE - 38 + 8, (120, 200, 255, 90)), (BASE - 38 + 16, (255, 200, 120, 90)), (BASE - 38 + 24, (255, 120, 120, 90)), (BASE, (255, 255, 0, 140))):
        d.line([(ox, yy), (ox + CW * 3, yy)], fill=cor)
    for j in range(3):
        d.line([(ox + j * CW + CW // 2, oy + 4), (ox + j * CW + CW // 2, oy + BASE)], fill=(255, 255, 255, 40))
    d.text((ox + 3, oy + 2), key, fill=(255, 255, 255, 255))
sheet = sheet.resize((sheet.width * Z, sheet.height * Z), Image.NEAREST)
sheet.save(out)
print(out, sheet.size)
